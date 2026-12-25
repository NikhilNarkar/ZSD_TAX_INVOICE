@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface for Tax Invoice'
@ObjectModel.supportedCapabilities: [ #OUTPUT_FORM_DATA_PROVIDER ]
define root view entity ZI_TAX_INV
  as select from    I_BillingDocument             as Header

    left outer join ZI_TAX_INV_CPHD_ITM           as CPHD_Ref   on Header.BillingDocument = CPHD_Ref.BillingDocument

    left outer join ztsd_einv_input               as _Dlv       on _Dlv.docno = Header.BillingDocument

    left outer join ztsd_ewb_dtls_n               as _Trn       on _Trn.docno = Header.BillingDocument

    left outer join I_Supplier                    as _Vend      on _Vend.Supplier = Header.YY1_Vend_BDH


    left outer join I_BillingDocumentItem         as ActiveItem on  Header.BillingDocument         = ActiveItem.BillingDocument
                                                                and ActiveItem.BillingDocumentItem = coalesce(
      CPHD_Ref.CPHD_ItemNo, '000010'
    )

  //    left outer join zei_invrefnum as irn
  //    on Header.BillingDocument = irn.docno

    left outer join ZI_INVREFNUM_LAST             as irnlast    on Header.BillingDocument = irnlast.Docno
    left outer join zei_invrefnum                 as irn        on  irn.docno   = irnlast.Docno
                                                                and irn.version = irnlast.Version


    left outer join I_SalesDocumentItem           as SalesItem  on  ActiveItem.SalesDocument     = SalesItem.SalesDocument
                                                                and ActiveItem.SalesDocumentItem = SalesItem.SalesDocumentItem

    left outer join I_SalesOrder                  as SO         on ActiveItem.SalesDocument = SO.SalesOrder

    left outer join ZI_TAX_INV_TAX_SUM            as TaxSum     on Header.BillingDocument = TaxSum.BillingDocument

    left outer join I_BillingDocumentPartner      as BillTo     on  Header.BillingDocument = BillTo.BillingDocument
                                                                and BillTo.PartnerFunction = 'AG'
    left outer join I_Address_2                   as BillToAddr on BillTo.AddressID = BillToAddr.AddressID
    left outer join I_Businesspartnertaxnumber    as BillToGST  on  BillTo.Customer     = BillToGST.BusinessPartner
                                                                and BillToGST.BPTaxType = 'IN3'

  // 5. Update ShipTo join to use ActiveItem instead of Item10
    left outer join I_SalesOrderPartner           as ShipTo     on  ActiveItem.SalesDocument = ShipTo.SalesOrder
                                                                and ShipTo.PartnerFunction   = 'WE'
    left outer join I_Address_2                   as ShipToAddr on ShipTo.AddressID = ShipToAddr.AddressID
    left outer join I_Businesspartnertaxnumber    as ShipToGST  on  ShipTo.Customer     = ShipToGST.BusinessPartner
                                                                and ShipToGST.BPTaxType = 'IN3'

  // Address-dependent GST (same logic as ZI_WORK_ORD: address GSTIN first, BP GSTIN as fallback)
    left outer join I_BusPartAddrDepdntTaxNmbr    as soldgst    on  BillTo.AddressID  = soldgst.BusinessPartnerAddressID
                                                                and soldgst.BPTaxType = 'IN3'
    left outer join I_BusPartAddrDepdntTaxNmbr    as shipgst    on  ShipTo.AddressID  = shipgst.BusinessPartnerAddressID
                                                                and shipgst.BPTaxType = 'IN3'

  // Country names for the full address
    left outer join I_CountryText                 as BillCtry   on  BillToAddr.Country = BillCtry.Country
                                                                and BillCtry.Language  = $session.system_language
    left outer join I_CountryText                 as ShipCtry   on  ShipToAddr.Country = ShipCtry.Country
                                                                and ShipCtry.Language  = $session.system_language

    left outer join I_PaymentTermsText            as pt         on Header.CustomerPaymentTerms = pt.PaymentTerms

    left outer join I_IncotermsClassificationText as incoterms  on Header.IncotermsClassification = incoterms.IncotermsClassification

  composition [0..*] of ZI_TAX_INV_ITEM  as _Items
  composition [0..*] of ZI_TAX_INV_ITEM1 as _Items1
  composition [0..*] of ZI_TAX_INV_ITEM2 as _Items2
  composition [0..*] of ZI_TAX_INV_ITEM3 as _Items3
{
  key Header.BillingDocument,

      cast( Header.BillingDocumentDate as abap.dats )                                     as InvoiceDate,

      //--- Delivery address from the Create IRN popup ---------------
      case when _Dlv.dlv_addr1 is null or _Dlv.dlv_addr1 = ''
           then ''
           else concat_with_space(
                  concat_with_space( _Dlv.dlv_addr1, _Dlv.dlv_addr2, 1 ),
                  _Dlv.dlv_loc, 1 )
      end                                                                                 as DeliveryAddressFull,

      _Dlv.dlv_name                                                                       as DeliveryName,
      _Dlv.dlv_pin                                                                        as DeliveryPin,
      _Dlv.dlv_stcd                                                                       as DeliveryStateCode,


      ActiveItem.SalesDocument                                                            as WorkOrderNo,
      ActiveItem.ReferenceSDDocument                                                      as ChallanNo,
      Header.PurchaseOrderByCustomer                                                      as PONumber,
      incoterms.IncotermsClassificationName                                               as FreightDesc,
      Header.CustomerPaymentTerms                                                         as PaymentTerms,

      ActiveItem.Plant                                                                    as Plant,
      irn.signed_qrcode                                                                   as QRCode,
      irn.irn                                                                             as IRNno,

      cast( pt.PaymentTermsDescription as abap.char( 1024 ) )                             as PaymentTermsDesc,

      case
        when pt.PaymentTermsDescription is not initial
        then cast( pt.PaymentTermsDescription as abap.char( 1024 ) )
        when pt.PaymentTermsName is not initial
        then cast( pt.PaymentTermsName as abap.char( 1024 ) )
        else cast( Header.CustomerPaymentTerms as abap.char( 1024 ) )
      end                                                                                 as PaymentTermsFull,
      _Trn.transdocno                                                                     as LrNo,
      _Trn.transdt                                                                        as LrDate,

      //      Header.YY1_VehicleNo_BDH as VehNo,
      //      Header.YY1_Vend_BDH as TransporterName,
      //      Header.YY1_VehicleType_BDH as ModeOfTransport,

      //--- Transport: e-way bill details -> e-invoice popup -> VF02 custom fields
      case
        when _Trn.vehno is not null and _Trn.vehno <> ''
          then cast( _Trn.vehno as abap.char(20) )
        when _Dlv.vehno is not null and _Dlv.vehno <> ''
          then cast( _Dlv.vehno as abap.char(20) )
        else cast( Header.YY1_VehicleNo_BDH as abap.char(20) )
      end                                                                                 as VehNo,

      case
        when _Trn.trans_nm is not null and _Trn.trans_nm <> ''
          then cast( _Trn.trans_nm as abap.char(80) )
        when _Dlv.transnm is not null and _Dlv.transnm <> ''
          then cast( _Dlv.transnm as abap.char(80) )
        when _Vend.SupplierName is not null
          then cast( _Vend.SupplierName as abap.char(80) )
        else cast( Header.YY1_Vend_BDH as abap.char(80) )
      end                                                                                 as TransporterName,

      case
        when _Trn.trans_mode is not null and _Trn.trans_mode <> ''
          then cast( _Trn.trans_mode as abap.char(10) )
        when _Dlv.transmode is not null and _Dlv.transmode <> ''
          then cast( _Dlv.transmode as abap.char(10) )
        else cast( Header.YY1_VehicleType_BDH as abap.char(10) )
      end                                                                                 as ModeOfTransport,
      //      Header.CreationTime as RemovalTime,
      tstmp_to_tims(
        tstmp_current_utctimestamp(),
        cast( 'INDIA' as abap.char(6) ),
        $session.client,
        'NULL'
      )                                                                                   as RemovalTime,

      case
        when SO.CustomerPurchaseOrderDate is not initial
        then cast( concat( substring( cast( SO.CustomerPurchaseOrderDate as abap.char(8) ), 7, 2 ),
               concat( '.', concat( substring( cast( SO.CustomerPurchaseOrderDate as abap.char(8) ), 5, 2 ),
               concat( '.', substring( cast( SO.CustomerPurchaseOrderDate as abap.char(8) ), 1, 4 ) ) ) ) )
             as abap.char(10) )
        else cast( '' as abap.char(10) )
      end                                                                                 as PODate,

      case
        when SO.CustomerPurchaseOrderDate is not initial
        then cast( concat( Header.PurchaseOrderByCustomer,
                   concat( ' / ',
                   concat( substring( cast( SO.CustomerPurchaseOrderDate as abap.char(8) ), 7, 2 ),
                   concat( '.', concat( substring( cast( SO.CustomerPurchaseOrderDate as abap.char(8) ), 5, 2 ),
                   concat( '.', substring( cast( SO.CustomerPurchaseOrderDate as abap.char(8) ), 1, 4 ) ) ) ) ) ) )
             as abap.char(50) )
        else cast( Header.PurchaseOrderByCustomer as abap.char(50) )
      end                                                                                 as PoNoDt,

      Header.TransactionCurrency                                                          as Currency,

      @Semantics.amount.currencyCode: 'Currency'
      Header.TotalNetAmount                                                               as TotalAmtBeforeTax,

      @Semantics.amount.currencyCode: 'Currency'
      TaxSum.TotalIGST                                                                    as AddIGST,

      @Semantics.amount.currencyCode: 'Currency'
      TaxSum.TotalCGST                                                                    as AddCGST,

      @Semantics.amount.currencyCode: 'Currency'
      TaxSum.TotalSGST                                                                    as AddSGST,

      @Semantics.amount.currencyCode: 'Currency'
      TaxSum.TotalTCS                                                                     as TCS,

      @Semantics.amount.currencyCode: 'Currency'
      coalesce( cast( TaxSum.TotalIGST as abap.dec(15,2) ), cast( 0 as abap.dec(15,2) ) ) +
      coalesce( cast( TaxSum.TotalCGST as abap.dec(15,2) ), cast( 0 as abap.dec(15,2) ) ) +
      coalesce( cast( TaxSum.TotalSGST as abap.dec(15,2) ), cast( 0 as abap.dec(15,2) ) ) as TotalGST,

      @Semantics.amount.currencyCode: 'Currency'
      Header.TotalTaxAmount                                                               as TotalTax,

      @Semantics.amount.currencyCode: 'Currency'
      TaxSum.TotalFreight                                                                 as Freight,

      @Semantics.amount.currencyCode: 'Currency'
      TaxSum.TotalInsurance                                                               as Insurance,

      @Semantics.amount.currencyCode: 'Currency'
      TaxSum.TotalFreightIns                                                              as FreightInsurance,

      @Semantics.amount.currencyCode: 'Currency'
      TaxSum.HeaderFreight                                                                as HeaderFreight,

      @Semantics.amount.currencyCode: 'Currency'
      TaxSum.HeaderInsurance                                                              as HeaderInsurance,

      @Semantics.amount.currencyCode: 'Currency'
      TaxSum.HeaderFreightIns                                                             as HeaderFreightInsurance,

      // NEW: IGST Rate Formatting (e.g., 18%, 12%, 5%, 0.1%)
      case
        when TaxSum.IGSTRateNum = 28.00 then cast( '28%' as abap.char(10) )
        when TaxSum.IGSTRateNum = 18.00 then cast( '18%' as abap.char(10) )
        when TaxSum.IGSTRateNum = 12.00 then cast( '12%' as abap.char(10) )
        when TaxSum.IGSTRateNum = 5.00  then cast( '5%' as abap.char(10) )
        when TaxSum.IGSTRateNum = 0.10  then cast( '0.1%' as abap.char(10) )
        when TaxSum.IGSTRateNum > 0     then cast( concat( cast( TaxSum.IGSTRateNum as abap.char(10) ), '%' ) as abap.char(10) )
        else cast( '' as abap.char(10) )
      end                                                                                 as IGSTRate,

      // NEW: CGST Rate Formatting (e.g., 9%, 6%, 2.5%, 0.05%)
      case
        when TaxSum.CGSTRateNum = 14.00 then cast( '14%' as abap.char(10) )
        when TaxSum.CGSTRateNum = 9.00  then cast( '9%' as abap.char(10) )
        when TaxSum.CGSTRateNum = 6.00  then cast( '6%' as abap.char(10) )
        when TaxSum.CGSTRateNum = 2.50  then cast( '2.5%' as abap.char(10) )
        when TaxSum.CGSTRateNum = 0.05  then cast( '0.05%' as abap.char(10) )
        when TaxSum.CGSTRateNum > 0     then cast( concat( cast( TaxSum.CGSTRateNum as abap.char(10) ), '%' ) as abap.char(10) )
        else cast( '' as abap.char(10) )
      end                                                                                 as CGSTRate,

      // NEW: SGST Rate Formatting
      case
        when TaxSum.SGSTRateNum = 14.00 then cast( '14%' as abap.char(10) )
        when TaxSum.SGSTRateNum = 9.00  then cast( '9%' as abap.char(10) )
        when TaxSum.SGSTRateNum = 6.00  then cast( '6%' as abap.char(10) )
        when TaxSum.SGSTRateNum = 2.50  then cast( '2.5%' as abap.char(10) )
        when TaxSum.SGSTRateNum = 0.05  then cast( '0.05%' as abap.char(10) )
        when TaxSum.SGSTRateNum > 0     then cast( concat( cast( TaxSum.SGSTRateNum as abap.char(10) ), '%' ) as abap.char(10) )
        else cast( '' as abap.char(10) )
      end                                                                                 as SGSTRate,

      BillToAddr.OrganizationName1                                                        as BillToName,
      case
        when soldgst.BPTaxNumber is null or soldgst.BPTaxNumber = ''
        then BillToGST.BPTaxNumber
        else soldgst.BPTaxNumber
      end                                                                                 as BillToGSTIN,
      BillToAddr.Region                                                                   as BillToState,
      cast( concat_with_space( coalesce( BillToAddr.StreetName, '' ),
            concat_with_space( coalesce( BillToAddr.CityName, '' ),
            concat_with_space( coalesce( BillToAddr.PostalCode, '' ), coalesce( BillToAddr.Country, '' ), 1 ), 1 ), 1 )
      as abap.char(200) )                                                                 as BillToAddressFull,

      ShipToAddr.OrganizationName1                                                        as ShipToName,
      case
        when shipgst.BPTaxNumber is null or shipgst.BPTaxNumber = ''
        then ShipToGST.BPTaxNumber
        else shipgst.BPTaxNumber
      end                                                                                 as ShipToGSTIN,
      ShipToAddr.Region                                                                   as ShipToState,
      cast( concat_with_space( coalesce( ShipToAddr.StreetName, '' ),
            concat_with_space( coalesce( ShipToAddr.CityName, '' ),
            concat_with_space( coalesce( ShipToAddr.PostalCode, '' ), coalesce( ShipToAddr.Country, '' ), 1 ), 1 ), 1 )
      as abap.char(200) )                                                                 as ShipToAddressFull,

      ShipToAddr.PostalCode                                                               as PIN,

      //--- Bill-to: all address parts for the full address block ----
      BillToAddr.HouseNumber                                                              as BillHouseNo,
      BillToAddr.StreetPrefixName1                                                        as BillStreetPrefix1,
      BillToAddr.StreetPrefixName2                                                        as BillStreetPrefix2,
      BillToAddr.StreetName                                                               as BillStreet,
      BillToAddr.StreetSuffixName1                                                        as BillStreetSuffix1,
      BillToAddr.StreetSuffixName2                                                        as BillStreetSuffix2,
      BillToAddr.DistrictName                                                             as BillDistrict,
      BillToAddr.CityName                                                                 as BillCity,
      BillToAddr.PostalCode                                                               as BillPin,
      BillCtry.CountryName                                                                as BillCountry,

      //--- Ship-to: all address parts for the full address block ----
      ShipToAddr.HouseNumber                                                              as ShipHouseNo,
      ShipToAddr.StreetPrefixName1                                                        as ShipStreetPrefix1,
      ShipToAddr.StreetPrefixName2                                                        as ShipStreetPrefix2,
      ShipToAddr.StreetName                                                               as ShipStreet,
      ShipToAddr.StreetSuffixName1                                                        as ShipStreetSuffix1,
      ShipToAddr.StreetSuffixName2                                                        as ShipStreetSuffix2,
      ShipToAddr.DistrictName                                                             as ShipDistrict,
      ShipToAddr.CityName                                                                 as ShipCity,
      ShipToAddr.PostalCode                                                               as ShipPin,
      ShipCtry.CountryName                                                                as ShipCountry,

      // 7. Output the category of the selected item
      SalesItem.SalesDocumentItemCategory,

      _Items,
      _Items1,
      _Items2,
      _Items3
}
where
      Header.BillingDocumentType =  'F2'
  and Header.Division            <> '20'
