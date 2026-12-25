CLASS zcl_tax_inv DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS escape_xml
      IMPORTING iv_in TYPE any
      RETURNING VALUE(rv_out) TYPE string.

    METHODS get_pdf
      IMPORTING im_v_bill       TYPE i_billingdocument-billingdocument
      EXPORTING ev_error        TYPE string
      RETURNING VALUE(rt_v_pdf) TYPE xstring.

ENDCLASS.



CLASS ZCL_TAX_INV IMPLEMENTATION.


  METHOD escape_xml.
    rv_out = |{ iv_in }|.
    IF rv_out IS INITIAL.
      RETURN.
    ENDIF.
    REPLACE ALL OCCURRENCES OF '&' IN rv_out WITH '&amp;'.
    REPLACE ALL OCCURRENCES OF '<' IN rv_out WITH '&lt;'.
    REPLACE ALL OCCURRENCES OF '>' IN rv_out WITH '&gt;'.
    REPLACE ALL OCCURRENCES OF '"' IN rv_out WITH '&quot;'.
  ENDMETHOD.


  METHOD get_pdf.
    DATA lv_step TYPE string.

    TRY.
        lv_step = 'FDP get_instance (service ZSD_TAX_INV_FDP)'.
        DATA(lo_fdp) = cl_fp_fdp_services=>get_instance(
          iv_service_definition = `ZSD_TAX_INV_FDP`
          iv_max_depth          = 1 ).

        lv_step = 'Set key BILLINGDOCUMENT'.
        DATA(lt_keys) = lo_fdp->get_keys( ).
        ASSIGN lt_keys[ name = 'BILLINGDOCUMENT' ] TO FIELD-SYMBOL(<ls_key>).
        IF sy-subrc <> 0.
          rt_v_pdf = |ERROR: key BILLINGDOCUMENT not found in FDP keys|.
          RETURN.
        ENDIF.
        <ls_key>-value = im_v_bill.

        lv_step = 'FDP read_to_xml_v2'.
        DATA(lv_xml) = lo_fdp->read_to_xml_v2( it_select = lt_keys ).
        IF lv_xml IS INITIAL.
          rt_v_pdf = |ERROR: FDP returned empty XML for document { im_v_bill }|.
          RETURN.
        ENDIF.

        lv_step = 'Form reader (form ZFORM_TAX_INV)'.
        DATA(lo_reader) = cl_fp_form_reader=>create_form_reader( `ZFORM_TAX_INV` ).
        DATA(lv_xdp_layout) = lo_reader->get_layout( ).

        lv_step = 'ADS render_pdf'.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_xml_data   = lv_xml
            iv_xdp_layout = lv_xdp_layout
            iv_locale     = 'en_US'
          IMPORTING
            ev_pdf        = DATA(lv_pdf_xstring) ).

        IF lv_pdf_xstring IS NOT INITIAL.
          rt_v_pdf = cl_web_http_utility=>encode_x_base64( lv_pdf_xstring ).
        ELSE.
          rt_v_pdf = |ERROR: render_pdf returned empty PDF.|.
        ENDIF.

      CATCH cx_root INTO DATA(lx_error).
        rt_v_pdf = |ERROR at [{ lv_step }]: { lx_error->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
