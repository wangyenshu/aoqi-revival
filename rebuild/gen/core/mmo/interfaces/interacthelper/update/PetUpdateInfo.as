// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.interacthelper.update
{
   import flash.display.DisplayObject;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public class PetUpdateInfo
   {
      
      public static const ChoosePanel_Default:int = 1;
      
      public static const ChoosePanel_WithFilter:int = 2;
      
      public var isCheckAnti:Boolean = true;
      
      public var type:String = PetUpateTypes.Type_Default;
      
      public var updateFun:Function = null;
      
      public var refreshPetInfoFunc:Function = null;
      
      public var preChoosePetCheckFunc:Function = null;
      
      public var beginChoosePetCheckFunc:Function = null;
      
      private var _initPetId:int = -1;
      
      public var weight:Number = 130;
      
      public var height:Number = 130;
      
      public var packerParentPanel:DisplayObject = null;
      
      public var choosePanle_url:String = "pet/choosepetpanel";
      
      public var choosePanle_clsName:String = "mmo.petdataservice.ChoosePetPanel";
      
      public var choosePanle_isAddInfoTips:Boolean = false;
      
      public var choosePanle_type:int = 1;
      
      public var choosePanle_raceIds2Show:Array = null;
      
      public var extParams:Object = null;
      
      public var choosePanle_filterFun:Function = null;
      
      public var learn_max_totalApp_num:int = 510;
      
      public var learn_max_singleApp_num:int = 255;
      
      public var Tips_OverLearn_TotalApp:String = "你的精灵已经满学习力啦，无需再提升了噢！";
      
      public var Tips_OverLearn_SingleApp:String = "你精灵的该项属性已经升满啦，无需再提升了噢！";
      
      public var learn_auto_check_singleBtnUpdate:Boolean = true;
      
      public var Tips_Learn_SingleAppBtnUpdateOver:String = "你精灵的该项属性已经升满啦，无需再提升了噢！";
      
      public var genius_max_gift_id:int = 4;
      
      public var Tips_OverGenius_MaxGiftId:String = "你的精灵已经是#giftDesc#或以上天赋啦，无需再提升了噢！";
      
      public var stargod_max_level:int = 6;
      
      public var Tips_OverStarGod_MaxLevel:String = "该星神已经满级，无需再提升星神经验了喔！";
      
      public var Tips_DefaultUpdate_Gray:String = null;
      
      private var _learnUpdateEndFunc:Function = null;
      
      public var learnUpdateEndDefaultCheck:Boolean = true;
      
      private var _geniusUpdateEndFunc:Function = null;
      
      public var geniusUpdateEndDefaultCheck:Boolean = true;
      
      private var _starGodUpdateEndFunc:Function = null;
      
      public var starGodUpdateEndDefaultCheck:Boolean = true;
      
      public function PetUpdateInfo()
      {
         super();
      }
      
      public static function getTotalPetApp(param1:int) : int
      {
         var _loc2_:IPetDataService = ServiceContainer.getService(IPetDataService);
         var _loc3_:PetBriefInfo = _loc2_.getPetByPetId(param1);
         return _loc3_.appMaxHp + _loc3_.appPhysicalAttack + _loc3_.appPhysicalDefence + _loc3_.appMagicAttack + _loc3_.appMagicDefence + _loc3_.appUltimateAttack + _loc3_.appUltimateDefence;
      }
      
      public static function getPetBriefInfoCopy(param1:int) : Object
      {
         var _loc2_:IPetDataService = ServiceContainer.getService(IPetDataService);
         var _loc3_:PetBriefInfo = _loc2_.getPetByPetId(param1);
         return {
            "ogl":_loc3_.iMaxHp + "#" + _loc3_.iPhysicalAttack + "#" + _loc3_.iPhysicalDefence + "#" + _loc3_.iMagicAttack + "#" + _loc3_.iMagicDefence + "#" + _loc3_.iUltimateAttack + "#" + _loc3_.iUltimateDefence + "#" + _loc3_.iSpeed,
            "og":_loc3_.gift,
            "petId":_loc3_.id
         };
      }
      
      public function get initPetId() : int
      {
         return this._initPetId;
      }
      
      public function setInitPetId(param1:int) : void
      {
         this._initPetId = param1;
      }
      
      public function get learnUpdateEndFunc() : Function
      {
         return this._learnUpdateEndFunc;
      }
      
      public function setLearnUpdateEndFunc(param1:Function) : void
      {
         this._learnUpdateEndFunc = param1;
      }
      
      public function get starGodUpdateEndFunc() : Function
      {
         return this._starGodUpdateEndFunc;
      }
      
      public function setStarGodUpdateEndFunc(param1:Function) : void
      {
         this._starGodUpdateEndFunc = param1;
      }
      
      public function get geniusUpdateEndFunc() : Function
      {
         return this._geniusUpdateEndFunc;
      }
      
      public function setGeniusUpdateEndFunc(param1:Function) : void
      {
         this._geniusUpdateEndFunc = param1;
      }
   }
}

