CLASS lsc_zi_tax_inv DEFINITION INHERITING FROM cl_abap_behavior_saver.
   PROTECTED SECTION.
     METHODS save_modified REDEFINITION.
 ENDCLASS.

 CLASS lsc_zi_tax_inv IMPLEMENTATION.
   METHOD save_modified.
     DATA wa_data TYPE zdb_tax_inv.

     IF update-zi_tax_inv_doc IS NOT INITIAL.
       LOOP AT update-zi_tax_inv_doc INTO DATA(ls_data).
         " Force the save to the database regardless of m_ind
         wa_data-billingdocument = ls_data-billingdocument.

         MODIFY zdb_tax_inv FROM @wa_data.
       ENDLOOP.
     ENDIF.
   ENDMETHOD.
 ENDCLASS.

 CLASS lhc_zi_tax_inv_doc DEFINITION INHERITING FROM cl_abap_behavior_handler.
   PRIVATE SECTION.
     METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
       IMPORTING REQUEST requested_authorizations FOR zi_tax_inv_doc RESULT result.


 ENDCLASS.

 CLASS lhc_zi_tax_inv_doc IMPLEMENTATION.
   METHOD get_global_authorizations.
     IF requested_authorizations-%update = if_abap_behv=>mk-on.
       result-%update = if_abap_behv=>auth-allowed.
     ENDIF.

   ENDMETHOD.
 ENDCLASS.


