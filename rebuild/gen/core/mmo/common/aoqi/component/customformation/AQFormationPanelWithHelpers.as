// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.customformation
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import mmo.common.aoqi.component.AQFormationPanel;
   import mmo.common.loader.LoadResUtil;
   import mmo.interfaces.formation.FormationPetInfo;
   import mmo.interfaces.formationpanelv2.IFormationPanelModelV2;
   import mmo.interfaces.formationpanelv2.icon.FormationIconConf;
   import mmo.interfaces.formationpanelv2.icon.IFormationIcon;
   import mmo.play.dialog.InteractUtil;
   
   public class AQFormationPanelWithHelpers extends AQFormationPanel
   {
      
      protected var _customFormationData:IAQCustomFormationData;
      
      public function AQFormationPanelWithHelpers(param1:IAQCustomFormationData, param2:* = null, param3:String = "")
      {
         super(param2,param3);
         this._customFormationData = param1;
      }
      
      public function setPanelParamInitedHandler(param1:Function) : AQFormationPanel
      {
         _onPanelParamInited = param1;
         return this;
      }
      
      override protected function beforeInitFormation() : void
      {
         super.beforeInitFormation();
         _panelParam.currentFormationId = this._customFormationData.curFormation.id;
         _panelParam.petList = function():*
         {
            return getPetList();
         };
         _panelParam.formationList = this._customFormationData.getFormationList();
      }
      
      private function getPetList() : Array
      {
         return this._customFormationData.getPetList();
      }
      
      override protected function getComponentConf() : Array
      {
         if(Boolean(_componentConfArr))
         {
            return _componentConfArr;
         }
         var _loc1_:FormationIconConf = this.getIconConf();
         return [_loc1_];
      }
      
      protected function getIconConf() : FormationIconConf
      {
         var iconConf:FormationIconConf = new FormationIconConf();
         iconConf.petpackIconCustomUpdateHandler = function(param1:IFormationIcon, param2:FormationPetInfo):*
         {
            onAddHelperTag(param1,param2);
         };
         iconConf.formationIconCustomUpdateHandler = function(param1:IFormationIcon, param2:FormationPetInfo):*
         {
            onAddHelperTag(param1,param2);
         };
         return iconConf;
      }
      
      protected function onAddHelperTag(param1:IFormationIcon, param2:FormationPetInfo) : void
      {
         var _loc3_:Sprite = null;
         var _loc4_:String = "TagHelper";
         var _loc5_:Sprite = this.getTagRes(param1,param2);
         if(Boolean(param1) && Boolean(param2) && this._customFormationData.checkIsHelper(param2.id))
         {
            _loc3_ = param1.getExtChild(_loc4_);
            if(_loc3_ == null)
            {
               _loc5_.name = _loc4_;
               param1.addExtChild(_loc5_);
            }
         }
         else if(Boolean(param1))
         {
            _loc3_ = param1.getExtChild(_loc4_);
            if(Boolean(_loc3_))
            {
               param1.removeExtChild(_loc3_);
            }
         }
      }
      
      protected function getTagRes(param1:IFormationIcon, param2:FormationPetInfo) : Sprite
      {
         var _loc3_:String = "aqcommonres/common_challenge";
         var _loc4_:String = "mmo.aqcommonres.ChallengeTagHelper";
         return this.getTagResWithPath(_loc3_,_loc4_);
      }
      
      protected function getTagResWithPath(param1:String, param2:String) : Sprite
      {
         var sp:Sprite = null;
         var filePath:String = param1;
         var className:String = param2;
         sp = new Sprite();
         LoadResUtil.downloadTempResNoLockHelper(filePath,className,function(param1:MovieClip):void
         {
            sp.addChild(param1);
         });
         sp.mouseChildren = false;
         sp.mouseEnabled = false;
         return sp;
      }
      
      override protected function onClickClose() : void
      {
         var _loc1_:IFormationPanelModelV2 = this._collection.model;
         this._customFormationData.setCurrentFormation(_loc1_.currentFormationId,0);
         this._customFormationData.cacheFormations();
         InteractUtil.applyCallback(this._customFormationData.updateFormationFun);
         super.onClickClose();
      }
   }
}

