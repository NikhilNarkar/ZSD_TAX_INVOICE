@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Aggregation for Tax Invoice'
define view entity ZI_TAX_INV_TAX_SUM
  as select from I_BillingDocumentItemPrcgElmnt
{
  key BillingDocument,

      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'JOIG' or ConditionType = 'JIIG'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as TotalIGST,

      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'JOCG' or ConditionType = 'JICG'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as TotalCGST,

      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'JOSG' or ConditionType = 'JISG'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as TotalSGST,

      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'JTC2'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as TotalTCS,

      -- NEW: Freight (ZIFI)
      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'ZIFI'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as TotalFreight,

      -- NEW: Insurance (ZINS)
      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'ZINS'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as TotalInsurance,

      -- NEW: Freight & Insurance (ZFII)
      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'ZFII'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as TotalFreightIns,
                
                
     @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'ZFIH'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as HeaderFreight,

  
      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'ZINH'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as HeaderInsurance,

      @Semantics.amount.currencyCode: 'Currency'
      sum( case when ConditionType = 'ZHFS'
                then cast( ConditionAmount as abap.dec(15,2) )
                else cast( 0 as abap.dec(15,2) ) end ) as HeaderFreightIns,

      -- Max Condition Rate for each tax type
      max( case when ConditionType = 'JOIG' or ConditionType = 'JIIG'
                then cast( ConditionRateValue as abap.dec(5,2) )
                else cast( 0 as abap.dec(5,2) ) end ) as IGSTRateNum,

      max( case when ConditionType = 'JOCG' or ConditionType = 'JICG'
                then cast( ConditionRateValue as abap.dec(5,2) )
                else cast( 0 as abap.dec(5,2) ) end ) as CGSTRateNum,

      max( case when ConditionType = 'JOSG' or ConditionType = 'JISG'
                then cast( ConditionRateValue as abap.dec(5,2) )
                else cast( 0 as abap.dec(5,2) ) end ) as SGSTRateNum,

      cast( 'INR' as abap.cuky ) as Currency
}
where ConditionInactiveReason = ''
group by
  BillingDocument
