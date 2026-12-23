// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.DisplayObject;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.money.MoneyType;
   
   public class MaterialPanelData
   {
      
      public static const TYPE_PANEL:int = 0;
      
      public static const TYPE_TIPS:int = 1;
      
      public static const TYPE_FURNITURE:int = 2;
      
      public static const TYPE_MONEY:int = 8;
      
      public static const TYPE_PET_EGG:int = 9;
      
      public static const TYPE_MASTER:int = 18;
      
      public static const TYPE_PET:int = 100;
      
      public static const TYPE_FAMILY:int = 114;
      
      public static const TYPE_FARM:int = 11;
      
      public static const TYPE_FLOWER:int = 19;
      
      public static const TYPE_STARGOD:int = 113;
      
      public static const TYPE_BUDDOMAIN:int = 20;
      
      public static const TYPE_GUARD_STONE:int = 21;
      
      public static const TYPE_FOSSIL:int = 22;
      
      public static const TYPE_ANTIQUE:int = 23;
      
      public static const TYPE_EQUIPMENT:int = 24;
      
      public static const TYPE_EAWAKEN:int = 25;
      
      public static const GOLDEN_FIGHT_TEAM_SCORE:int = 121;
      
      public static const TYPE_FAIRY:int = 124;
      
      public static const TYPE_NICKNAMECARD:int = 128;
      
      public static const TYPE_NOBLE_SCORE:int = 129;
      
      public static const TYPE_MONEY_NOAUTOSCALE:int = 130;
      
      public static const TYPE_HOMELAND_ITEM:int = 133;
      
      public static const TYPE_SUMMARY:int = 999;
      
      public static const type_class_map:Object = {
         0:{
            "f":"material/itemgetpanel",
            "c":"mmo.material.panel.Panel"
         },
         1:{
            "f":"material/itemgettips",
            "c":"mmo.material.panel.Tips"
         },
         2:{
            "f":"material/furnituregetpanel",
            "c":"mmo.material.panel.FurnitrueGetPanel_Res"
         },
         8:{
            "f":"material/moneypanel",
            "c":"mmo.material.panel.NewMoneyPanel"
         },
         9:{
            "f":"material/itemgetpanel",
            "c":"mmo.material.panel.PetEggPanel"
         },
         11:{
            "f":"material/farmgetpanel",
            "c":"mmo.material.panel.FarmGetPanel_Res"
         },
         100:{
            "f":"material/itemgetpanel",
            "c":"mmo.material.panel.PetPanel"
         },
         18:{
            "f":"material/moneypanel",
            "c":"mmo.material.panel.NewMoneyPanel"
         },
         114:{
            "f":"material/moneypanel",
            "c":"mmo.material.panel.NewMoneyPanel"
         },
         113:{
            "f":"material/stargotpanel",
            "c":"mmo.material.panel.StarGodPanel"
         },
         19:{
            "f":"material/flowergetpanel",
            "c":"mmo.material.panel.FlowerGetPanel_Res"
         },
         20:{
            "f":"material/buddomainitemgetpanel",
            "c":"mmo.material.panel.BudDomainItemGetPanel_Res"
         },
         21:{
            "f":"material/guardstonegetpanel",
            "c":"mmo.material.panel.GuardStoneGetPanel_Res"
         },
         22:{
            "f":"material/itemgetpanel",
            "c":"mmo.material.panel.Panel"
         },
         23:{
            "f":"material/itemgetpanel",
            "c":"mmo.material.panel.Panel"
         },
         24:{
            "f":"material/itemgetpanel",
            "c":"mmo.material.panel.Panel"
         },
         25:{
            "f":"material/itemgetpanel",
            "c":"mmo.material.panel.Panel"
         },
         121:{
            "f":"material/moneypanel",
            "c":"mmo.material.panel.NewMoneyPanel"
         },
         124:{
            "f":"material/fairygetpanel",
            "c":"mmo.material.panel.NewFairyGetPanel"
         },
         128:{
            "f":"material/nicknamecardpanel",
            "c":"mmo.material.panel.NewNickNameCardGetPanel"
         },
         129:{
            "f":"material/moneypanel",
            "c":"mmo.material.panel.NewMoneyPanel"
         },
         130:{
            "f":"material/moneypanel",
            "c":"mmo.material.panel.NewMoneyPanel"
         },
         133:{
            "f":"material/itemgetpanel",
            "c":"mmo.material.panel.Panel"
         },
         999:{
            "f":"material/summarygetpanel",
            "c":"mmo.material.panel.SummaryGetPanel_Res"
         }
      };
      
      private var _panelType:int;
      
      private var _commonData:MaterialCommonData;
      
      private var _funcBack:Function;
      
      public var mName:String;
      
      public var view:DisplayObject;
      
      public function MaterialPanelData()
      {
         super();
      }
      
      public static function createPanelData(param1:Function, param2:MaterialCommonData) : MaterialPanelData
      {
         var _loc3_:int = 0;
         if(param2.type == MaterialTypes.SUMMARY)
         {
            _loc3_ = TYPE_SUMMARY;
         }
         else if(param2.type == MaterialTypes.FOSSIL)
         {
            _loc3_ = TYPE_FOSSIL;
         }
         else if(param2.type == MaterialTypes.ANTIQUE)
         {
            _loc3_ = TYPE_ANTIQUE;
         }
         else if(param2.type == MaterialTypes.BUDDOMAIN_ITEM)
         {
            _loc3_ = TYPE_BUDDOMAIN;
         }
         else if(param2.type == MaterialTypes.TYPE_STARGOD)
         {
            _loc3_ = TYPE_STARGOD;
         }
         else if(param2.type == MaterialTypes.TYPE_PET)
         {
            _loc3_ = TYPE_PET;
         }
         else if(param2.type == MaterialTypes.MONEY)
         {
            if(param2.id == MoneyType.FRIENDSHIP_POINT)
            {
               _loc3_ = TYPE_MONEY_NOAUTOSCALE;
            }
            else
            {
               _loc3_ = TYPE_MONEY;
            }
         }
         else if(param2.type == MaterialTypes.TYPE_FAMILY)
         {
            _loc3_ = TYPE_FAMILY;
         }
         else if(param2.type == MaterialTypes.PET_EGG)
         {
            _loc3_ = TYPE_PET_EGG;
         }
         else if(param2.type == MaterialTypes.FURNITURE)
         {
            _loc3_ = TYPE_FURNITURE;
         }
         else if(param2.type == MaterialTypes.PLANT_ITEM)
         {
            _loc3_ = TYPE_FARM;
         }
         else if(param2.type == MaterialTypes.MASTER_ITEM)
         {
            _loc3_ = TYPE_MASTER;
         }
         else if(param2.type == MaterialTypes.FLOWER_ITEM)
         {
            _loc3_ = TYPE_FLOWER;
         }
         else if(param2.type == MaterialTypes.GOLDEN_FIGHT_TEAM_SCORE)
         {
            _loc3_ = GOLDEN_FIGHT_TEAM_SCORE;
         }
         else if(param2.type == MaterialTypes.GUARD_STONE)
         {
            _loc3_ = TYPE_GUARD_STONE;
         }
         else if(param2.type == MaterialTypes.HERO_FAIRY)
         {
            _loc3_ = TYPE_FAIRY;
         }
         else if(param2.type == MaterialTypes.NICKNAMECARD)
         {
            _loc3_ = TYPE_NICKNAMECARD;
         }
         else if(param2.type == MaterialTypes.NOBLE_SCORE)
         {
            _loc3_ = TYPE_NOBLE_SCORE;
         }
         else if(param2.type == MaterialTypes.E4P_AWAKEN_ITEM)
         {
            _loc3_ = TYPE_EAWAKEN;
         }
         else if(param2.type == MaterialTypes.EQUIPMENT4PET_ITEM)
         {
            _loc3_ = TYPE_EQUIPMENT;
         }
         else if(param2.type == TYPE_HOMELAND_ITEM)
         {
            _loc3_ = TYPE_HOMELAND_ITEM;
         }
         else
         {
            _loc3_ = TYPE_PANEL;
         }
         return createMaterialData(param1,_loc3_,param2);
      }
      
      public static function createTipsData(param1:Function, param2:int, param3:int, param4:int) : MaterialPanelData
      {
         return createMaterialData(param1,TYPE_TIPS,new MaterialCommonData(param2,param3,param4));
      }
      
      private static function createMaterialData(param1:Function, param2:int, param3:MaterialCommonData) : MaterialPanelData
      {
         var _loc4_:MaterialPanelData = new MaterialPanelData();
         _loc4_._funcBack = param1;
         _loc4_._panelType = param2;
         _loc4_._commonData = param3;
         return _loc4_;
      }
      
      public function get panelType() : int
      {
         return this._panelType;
      }
      
      public function get commonData() : MaterialCommonData
      {
         return this._commonData;
      }
      
      public function get funcBack() : Function
      {
         return this._funcBack;
      }
      
      public function get materialType() : int
      {
         return this._commonData.type;
      }
      
      public function get mid() : int
      {
         return this._commonData.id;
      }
      
      public function get num() : int
      {
         return this._commonData.num;
      }
   }
}

