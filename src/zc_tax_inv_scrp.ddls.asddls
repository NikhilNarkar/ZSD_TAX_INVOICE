@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Domestic Tax Invoice'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: {
  typeName: 'Tax Invoice',
  typeNamePlural: 'Tax Invoices',
  title: { type: #STANDARD, value: 'BillingDocument' }
}
define root view entity ZC_TAX_INV_SCRP
  provider contract transactional_query
  as projection on ZI_TAX_INV_SCRP
{
      @UI.facet: [{ id: 'DocInfo', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'Document Info', position: 10 }]
      
      @UI.lineItem:       [{ position: 10, label: 'Billing Document' }]
      @UI.identification: [{ position: 10, label: 'Billing Document' }]
      @UI.selectionField: [{ position: 10 }]
      
  key BillingDocument,

      @UI.lineItem:       [{ position: 20, label: 'Invoice Date' }]
      @UI.identification: [{ position: 20, label: 'Invoice Date' }]
        @UI.selectionField: [{ position: 20 }]
      @EndUserText.label: 'Invoice Date'
      @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: false }
      InvoiceDate,
      
     
       @UI.lineItem:       [{ position: 30, label: 'Customer Name' }]
      @UI.identification: [{ position: 30, label: 'Customer Name' }]
       @UI.selectionField: [{ position: 30 }]
      @EndUserText.label: 'Customer Name'
      BillToName,

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_TAX_INV_VE_SCRP'
      virtual FileName  : abap.char( 50 ),

      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_TAX_INV_VE_SCRP'
      @Semantics.mimeType: true
      virtual MimeType  : abap.char( 50 ),

      @UI.lineItem:       [{ position: 60, label: 'PDF Status' }]
      @UI.identification: [{ position: 60, label: 'PDF Status' }]
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_TAX_INV_VE_SCRP'
      virtual PdfStatus : abap.char( 255 ),

      @UI.identification: [{ position: 40, label: 'Preview PDF' }]
      @UI.lineItem:       [{ position: 50, label: 'Preview PDF' }]
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_TAX_INV_VE_SCRP'
      @Semantics.largeObject: {
        mimeType: 'MimeType',
        fileName: 'FileName',
        contentDispositionPreference: #INLINE
      }
      virtual Attachment : abap.rawstring( 0 )
}
