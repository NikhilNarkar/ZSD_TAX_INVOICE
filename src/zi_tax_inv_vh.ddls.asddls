@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'search help for tax invoice'
@Metadata.ignorePropagatedAnnotations: true
define view entity zi_tax_inv_vh as select from  I_BillingDocument
   
{
  key BillingDocument

  
  
}
//where BillingDocumentType = 'F2'
