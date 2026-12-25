@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Helper: Find CPHD Item for Billing'
define view entity ZI_TAX_INV_CPHD_ITM 
  as select from I_BillingDocumentItem as bdi
  inner join I_SalesDocumentItem as sdi
    on  bdi.SalesDocument = sdi.SalesDocument
    and bdi.SalesDocumentItem = sdi.SalesDocumentItem
    and sdi.SalesDocumentItemCategory = 'CPHD'
{
  key bdi.BillingDocument,
  min(bdi.BillingDocumentItem) as CPHD_ItemNo
}
group by bdi.BillingDocument
