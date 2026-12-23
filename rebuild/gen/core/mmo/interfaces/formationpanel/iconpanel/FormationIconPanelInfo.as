// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.iconpanel
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.formationpanel.FormationPanelInfo;
   import mmo.interfaces.formationpanel.IFormationPanelModel;
   import mmo.interfaces.formationpanel.transform.FormationTransformBarInfo;
   import mmo.interfaces.multipleformpet.MultipleFormSwitchType;
   
   public class FormationIconPanelInfo extends FormationPanelInfo
   {
      
      public var imageCls:String = "mmo.formationpanel.FormationImage_res";
      
      private var _imageInitX:Number = 414.8;
      
      private var _imageInitY:Number = 379.55;
      
      public var iconPanelCls:String = "mmo.formationpanel.IconPanel_res";
      
      public var DeltaImgIconX:Number = 192.8;
      
      public var DeltaImgIconY:Number = -189.5;
      
      public var domain:ApplicationDomain = ApplicationDomain.currentDomain;
      
      public var petIconInitX:Number = 607.6;
      
      public var petIconInitY:Number = 190.05;
      
      public var petIconIntervalX:Number = 81.5;
      
      public var petIconIntervalY:Number = 78.3;
      
      public var petIconNumX:int = 3;
      
      public var petIconNumY:int = 4;
      
      public var packageTabCls:String = "mmo.formationpanel.PackageTab_res";
      
      public var packageTabPt:Array = [[574.35,74.5],[613.9,74.5]];
      
      public var pagingPetListCls:String = "mmo.formationpanel.PagingPetListRes";
      
      public var isShowAttAndJobFilter:Boolean = false;
      
      public var isShowPagingComponent:Boolean = true;
      
      public var isShowPagingIndicator:Boolean = true;
      
      public var isSyncPetPackage:Boolean = true;
      
      public var lockPets:Object = {};
      
      public var reservedPetIconIndexs:Array = [];
      
      public var borrowPetIconX:Number = 810.3;
      
      public var borrowPetIconY:Number = 386.95;
      
      public var petIconSortable:Boolean = false;
      
      public var petIconLimitVip:Boolean;
      
      public var petIconClickableWhenNoHp:Boolean = true;
      
      public var petIconIsShowSummonedPet:Boolean = true;
      
      public var petIconIsShowPackageTab:Boolean = false;
      
      public var largePetFitOnlyOneFormationIcon:Boolean = false;
      
      public var isUseSuperFormation:Boolean = false;
      
      public var canOperateSummonedPetInPack:Boolean = false;
      
      public var isFlipX:Boolean = false;
      
      public var summonedPetNum:int = 1;
      
      public var summonUpdateStrategyType:int = 0;
      
      public var summonLightUpStrategyType:int = 0;
      
      public var DeltaImgFormationIconX:Number = 84.25;
      
      public var DeltaImgFormationIconY:Number = -182.85000000000002;
      
      public var formationIconInitX:Number = 499.05;
      
      public var formationIconInitY:Number = 195.7;
      
      public var formationIconIntervalX:Number = -85.15;
      
      private var _defaultFormationIconIntervalX:Number;
      
      public var formationIconIntervalY:Number = 84.3;
      
      public var largeIconChooseCls:String = "mmo.formationpanel.LargeIconChoose_res";
      
      public var formationIconCls:String = "mmo.formationpanel.FomationIconBack_res";
      
      public var summonedIconCls:String = "mmo.formationpanel.SummonedIconBack_res";
      
      public var summonedIconMore:String = "mmo.formationpanel.SummonedIconMore_res";
      
      public var summonedMorePanel:String = "mmo.formationpanel.SummonedMorePanel_res";
      
      public var summonedMorePanelExt:String = "mmo.formationpanel.SummonedMorePaneExt_res";
      
      public var petIconBackCls:String = "mmo.formationpanel.FormationImageIcon_res";
      
      public var largePetIconBackCls:String = "mmo.formationpanel.FormationImageLargeIcon_res";
      
      public var petIconCls:String = "mmo.formationpanel.PetIcon_res";
      
      public var petIconVipCls:String = "mmo.formationpanel.VipUnlockTips_res";
      
      public var shieldCls:String = "mmo.formationpanel.Shield_res";
      
      public var canOperateTransform:Boolean = true;
      
      public var transformBarInfo:FormationTransformBarInfo = new FormationTransformBarInfo();
      
      public var allEffectIconConf:FormationAllEffectIconConf;
      
      public var canSwitchForm:Boolean = true;
      
      public var defaultSwitchFormType:MultipleFormSwitchType = MultipleFormSwitchType.MY_PACKAGE;
      
      public var switchFormMap:Object = {};
      
      public var switchFormHandler:Function = null;
      
      public function FormationIconPanelInfo(param1:IFormationPanelModel)
      {
         super();
         this.domain = param1.domain;
         this.transformBarInfo.domain = param1.domain;
         this._defaultFormationIconIntervalX = this.formationIconIntervalX;
         this.allEffectIconConf = new FormationAllEffectIconConf(param1);
      }
      
      public function get imageInitX() : Number
      {
         return this._imageInitX;
      }
      
      public function set imageInitX(param1:Number) : void
      {
         this._imageInitX = param1;
         this.transformBarInfo.transformBarX = this._imageInitX - 74.15;
      }
      
      public function get imageInitY() : Number
      {
         return this._imageInitY;
      }
      
      public function set imageInitY(param1:Number) : void
      {
         this._imageInitY = param1;
         this.transformBarInfo.transformBarY = this._imageInitY - 260.4;
      }
      
      public function set usingSummonedMorePanelExt(param1:Boolean) : void
      {
         this.allEffectIconConf.usingSummonedMorePanelExt = param1;
      }
      
      public function get usingSummonedMorePanelExt() : Boolean
      {
         return this.allEffectIconConf.usingSummonedMorePanelExt;
      }
      
      public function get showTransformBar() : Boolean
      {
         return this.allEffectIconConf.showTransformBar;
      }
      
      public function set showTransformBar(param1:Boolean) : void
      {
         this.allEffectIconConf.showTransformBar = param1;
      }
      
      public function setFormationCoordinate(param1:int, param2:int) : void
      {
         this.imageInitX = param1;
         this.imageInitY = param2;
         this.petIconInitX = param1 + this.DeltaImgIconX;
         this.petIconInitY = param2 + this.DeltaImgIconY;
         this.formationIconInitX = param1 + this.DeltaImgFormationIconX;
         this.formationIconInitY = param2 + this.DeltaImgFormationIconY;
      }
      
      public function get defaultFormationIconIntervalX() : Number
      {
         return this._defaultFormationIconIntervalX;
      }
   }
}

