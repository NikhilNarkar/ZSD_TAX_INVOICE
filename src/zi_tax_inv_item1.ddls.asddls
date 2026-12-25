@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Invoice Items'
@ObjectModel.supportedCapabilities: [ #OUTPUT_FORM_DATA_PROVIDER ]
define view entity ZI_TAX_INV_ITEM1
  as select from I_BillingDocumentItem as Item
  
  left outer join I_ProductPlantBasic as PlantBasic 
    on  Item.Product = PlantBasic.Product
    and Item.Plant   = PlantBasic.Plant
    
    left outer join I_BillingDocumentItemPrcgElmnt as Pricing
      on  Item.BillingDocument     = Pricing.BillingDocument
      and Item.BillingDocumentItem = Pricing.BillingDocumentItem
      and Pricing.ConditionType    = 'ZBAS' 
      
    -- 2. Discount Condition (ZDIS)
    left outer join I_BillingDocumentItemPrcgElmnt as PrcgZB00
      on  Item.BillingDocument     = PrcgZB00.BillingDocument
      and Item.BillingDocumentItem = PrcgZB00.BillingDocumentItem
      and PrcgZB00.ConditionType   = 'ZB00'
      
    -- 3. FII Condition (ZFII)
    left outer join I_BillingDocumentItemPrcgElmnt as PrcgZFII
      on  Item.BillingDocument     = PrcgZFII.BillingDocument
      and Item.BillingDocumentItem = PrcgZFII.BillingDocumentItem
      and PrcgZFII.ConditionType   = 'ZFII'
      
    -- 4. IFI Condition (ZIFI)
    left outer join I_BillingDocumentItemPrcgElmnt as PrcgZIFI
      on  Item.BillingDocument     = PrcgZIFI.BillingDocument
      and Item.BillingDocumentItem = PrcgZIFI.BillingDocumentItem
      and PrcgZIFI.ConditionType   = 'ZIFI'
      
       left outer join I_BillingDocumentItemPrcgElmnt as PrcgZFIH
      on  Item.BillingDocument     = PrcgZFIH.BillingDocument
      and Item.BillingDocumentItem = PrcgZFIH.BillingDocumentItem
      and PrcgZFIH.ConditionType   = 'ZFIH'
      
       left outer join I_BillingDocumentItemPrcgElmnt as PrcgZHFS
      on  Item.BillingDocument     = PrcgZHFS.BillingDocument
      and Item.BillingDocumentItem = PrcgZHFS.BillingDocumentItem
      and PrcgZHFS.ConditionType   = 'ZHFS'
      
       left outer join I_BillingDocumentItemPrcgElmnt as PrcgZINH
      on  Item.BillingDocument     = PrcgZINH.BillingDocument
      and Item.BillingDocumentItem = PrcgZINH.BillingDocumentItem
      and PrcgZINH.ConditionType   = 'ZINH'
      
    -- 5. INS Condition (ZINS)
    left outer join I_BillingDocumentItemPrcgElmnt as PrcgZINS
      on  Item.BillingDocument     = PrcgZINS.BillingDocument
      and Item.BillingDocumentItem = PrcgZINS.BillingDocumentItem
      and PrcgZINS.ConditionType   = 'ZINS'
  // 1. Join Sales Document Item to get the Item Category for each line
  left outer join I_SalesDocumentItem as SalesItem
    on  Item.SalesDocument = SalesItem.SalesDocument
    and Item.SalesDocumentItem = SalesItem.SalesDocumentItem

  // 2. Join the Helper View (from the previous step) to check if the whole invoice has CPHD
  left outer join ZI_TAX_INV_CPHD_ITM as CheckCPHD
    on Item.BillingDocument = CheckCPHD.BillingDocument
    
  association to parent ZI_TAX_INV as _Header
    on $projection.BillingDocument = _Header.BillingDocument
{
  key Item.BillingDocument,
  key Item.BillingDocumentItem,
  Item.YY1_Packaging_BDI,
  
      Item.YY1_MaterialDescriptio_BDI as Description,
      PlantBasic.ConsumptionTaxCtrlCode as HSNCode,
      
      @Semantics.quantity.unitOfMeasure: 'UoM'
      Item.BillingQuantity as Qty,
      Item.BillingQuantityUnit as UoM,
      
      @Semantics.amount.currencyCode: 'Currency'
//      cast( coalesce( Pricing.ConditionRateValue, 0 )  as abap.dec( 15, 2 ) )
//        + cast( coalesce( PrcgZB00.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//        + cast( coalesce( PrcgZFII.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//        + cast( coalesce( PrcgZIFI.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//        + cast( coalesce( PrcgZINH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//        + cast( coalesce( PrcgZFIH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//        + cast( coalesce( PrcgZHFS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//        + cast( coalesce( PrcgZINS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) as Rate,

cast( 
          ( cast( coalesce( Pricing.ConditionRateValue, 0 )  as abap.dec( 15, 2 ) ) 
            * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
            
            + ( cast( coalesce( PrcgZB00.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
            * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
            
        + ( cast( coalesce( PrcgZFII.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
            * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
            
        + ( cast( coalesce( PrcgZIFI.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
            * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
            
        + ( cast( coalesce( PrcgZINH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
            * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
            
        + ( cast( coalesce( PrcgZFIH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
            * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
            
        + ( cast( coalesce( PrcgZHFS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
            * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
            
        + ( cast( coalesce( PrcgZINS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
            * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
            
      as abap.dec( 15, 2 ) ) as Rate,
      
      
      Pricing.ConditionCurrency as Currency,
      
      @Semantics.amount.currencyCode: 'Currency'
//       cast( Item.BillingQuantity as abap.dec( 15, 2 ) )
//        * ( cast( coalesce( Pricing.ConditionRateValue, 0 )  as abap.dec( 15, 2 ) )
//          + cast( coalesce( PrcgZB00.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//          + cast( coalesce( PrcgZFII.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//           + cast( coalesce( PrcgZINH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//        + cast( coalesce( PrcgZFIH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//        + cast( coalesce( PrcgZHFS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//          + cast( coalesce( PrcgZIFI.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
//          + cast( coalesce( PrcgZINS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
//          ) as Amnt,

cast( 
        cast( Item.BillingQuantity as abap.dec( 15, 2 ) )
        * cast( 
            ( 
                ( cast( coalesce( Pricing.ConditionRateValue, 0 )  as abap.dec( 15, 2 ) ) 
                  * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
                  
                  + ( cast( coalesce( PrcgZB00.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
            * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
            
                  
              + ( cast( coalesce( PrcgZFII.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
                  * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
                  
              + ( cast( coalesce( PrcgZINH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
                  * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
                  
              + ( cast( coalesce( PrcgZFIH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
                  * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
                  
              + ( cast( coalesce( PrcgZHFS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
                  * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
                  
              + ( cast( coalesce( PrcgZIFI.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
                  * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
                  
              + ( cast( coalesce( PrcgZINS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) 
                  * case when Item.DistributionChannel = '20' then cast( coalesce( Item.PriceDetnExchangeRate, 1 ) as abap.dec( 15, 5 ) ) else 1 end )
              ) 
            as abap.dec( 15, 2 ) ) 
      as abap.dec( 15, 2 ) ) as Amnt,
      
      _Header
}
where Item.BillingQuantity > 0
  // 3. The Logic: If the invoice has CPHD, keep only CPHD items. If not, keep all items.
  and ( 
        ( CheckCPHD.BillingDocument is not null and SalesItem.SalesDocumentItemCategory = 'CPHD' )
        or 
        ( CheckCPHD.BillingDocument is null )
      )
