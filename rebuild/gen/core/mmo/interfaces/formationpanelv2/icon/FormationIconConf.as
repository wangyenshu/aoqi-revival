// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv2.icon
{
   import flash.display.DisplayObjectContainer;
   import flash.geom.Point;
   import mmo.interfaces.carry.CarrySwitchType;
   import mmo.interfaces.formationpanelv2.FormationPanelComponentConf;
   import mmo.interfaces.multipleformpet.MultipleFormSwitchType;
   
   public class FormationIconConf extends FormationPanelComponentConf
   {
      
      public var totalIconNum:int = 9;
      
      public var formationIconCls:String = "mmo.formationpanelv2.FormationPetIcon";
      
      public var packageIconCls:String = "mmo.formationpanelv2.PetPackagePetIcon";
      
      public var packagePetIconNumX:int = 4;
      
      public var packagePetIconNumY:int = 4;
      
      public var pagingPetListCls:String = "mmo.formationpanelv2.PagingPetList";
      
      public var packageTabCls:String = "mmo.formationpanelv2.PackageTab";
      
      public var iconChooseCls:String = "mmo.formationpanelv2.ChooseIcon";
      
      public var packageTabPt:Point = new Point(580.45,93.45);
      
      public var pagingPetListPt:Point = new Point(532.6,75.15);
      
      public var petIconClickableWhenNoHp:Boolean = true;
      
      public var petIconIntervalX:Number = 78.5;
      
      public var petIconIntervalY:Number = 76.35;
      
      public var petIconInitX:Number = 612.4;
      
      public var petIconInitY:Number = 201.85;
      
      public var petIconIsShowSummonedPet:Boolean = true;
      
      public var formationIconInitX:Number = 448.1;
      
      public var formationIconInitY:Number = 251.15;
      
      public var formationIconIntervalX:Number = -85.2;
      
      public var formationIconIntervalY:Number = 83.8;
      
      public var isShowAttAndJobFilter:Boolean = false;
      
      public var isShowPagingComponent:Boolean = true;
      
      public var isShowPagingIndicator:Boolean = true;
      
      public var isSyncPetPackage:Boolean = true;
      
      public var petIconIsShowPackageTab:Boolean = true;
      
      public var defaultPackageTab:int = 0;
      
      public var initialBorrowedPet:Boolean = false;
      
      public var petIconSortable:Boolean = false;
      
      public var petIconLimitVip:Boolean = true;
      
      public var canOperateSummonedPetInPack:Boolean = false;
      
      public var summonUpdateStrategyType:int = 0;
      
      public var summonLightUpStrategyType:int = 0;
      
      public var summonedPetNum:int = 1;
      
      public var canOperateTransform:Boolean = true;
      
      public var largePetFitOnlyOneFormationIcon:Boolean = false;
      
      public var borrowPetTabCls:String = "mmo.formationpanelv2.RentPetTab";
      
      public var borrowX:Number = 585;
      
      public var borrowY:Number = 141;
      
      public var isShowBorrowTab:Boolean = true;
      
      public var borrowPetItemCls:Array = ["mmo.formationpanelv2.RentPetIcon"];
      
      public var borrowInterval:Number = 130;
      
      public var operationLayer:DisplayObjectContainer = null;
      
      public var canSwitchForm:Boolean = true;
      
      public var defaultSwitchFormType:MultipleFormSwitchType = MultipleFormSwitchType.MY_PACKAGE;
      
      public var switchFormMap:Object = {};
      
      public var switchFormHandler:Function = null;
      
      public var beforeSwitchFormHandler:Function = null;
      
      public var petpackIconCustomUpdateHandler:Function = null;
      
      public var formationIconCustomUpdateHandler:Function = null;
      
      public var defaultCarrySwitchType:CarrySwitchType = CarrySwitchType.MY_PACKAGE;
      
      public var switchCarriedPetEnabled:Boolean = true;
      
      public var canCancelSummon:Boolean = false;
      
      public var firstPagePetNeedEffectChangeEvt:Boolean = false;
      
      private const INDEX_VIP_LV_N:Object = {
         12:1,
         13:1,
         14:2,
         15:2,
         16:2,
         17:3,
         18:3,
         19:3,
         20:4,
         21:4,
         22:4,
         23:5,
         24:5,
         25:5,
         26:6,
         27:6,
         28:6,
         29:6
      };
      
      private const INDEX_VIP_LV_O:Object = {
         11:1,
         12:1,
         13:2,
         14:2,
         15:3,
         16:3,
         17:4,
         18:4,
         19:5,
         20:5,
         21:6,
         22:6,
         23:6
      };
      
      public const INDEX_VIP_LV:Object = this.INDEX_VIP_LV_N;
      
      public function FormationIconConf()
      {
         super();
      }
   }
}

