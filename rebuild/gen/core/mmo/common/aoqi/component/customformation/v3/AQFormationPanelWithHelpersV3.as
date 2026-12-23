// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.customformation.v3
{
   import com.fairygui.GComponent;
   import com.fairygui.UIPackage;
   import mmo.common.aoqi.component.AQFormationPanelV3;
   import mmo.common.aoqi.component.customformation.IAQCustomFormationData;
   import mmo.interfaces.formation.FormationPetInfo;
   import mmo.interfaces.formationpanelv3.icon.IFormationIconV3;
   import mmo.play.dialog.InteractUtil;
   
   public class AQFormationPanelWithHelpersV3 extends AQFormationPanelV3
   {
      
      protected var _customFormationData:IAQCustomFormationData;
      
      public function AQFormationPanelWithHelpersV3(param1:IAQCustomFormationData)
      {
         super();
         this._customFormationData = param1;
      }
      
      override protected function initParams() : void
      {
         super.initParams();
         _panelParam.currentFormationId = this._customFormationData.curFormation.id;
         _panelParam.currentFormationPlanId = this._customFormationData.curFormation.planId;
         _panelParam.petList = this._customFormationData.getPetList;
         _panelParam.formationList = this._customFormationData.getFormationList();
         _panelParam.formationIconCustomUpdateHandler = this.onAddHelperTag;
         _panelParam.packageIconCustomUpdateHandler = this.onAddHelperTag;
         _panelParam.isShowBorrowedPet = false;
         _panelParam.showing_ride = true;
      }
      
      protected function onAddHelperTag(param1:IFormationIconV3, param2:FormationPetInfo) : void
      {
         var _loc3_:GComponent = null;
         var _loc4_:String = "TagHelper";
         var _loc5_:GComponent = this.getTagRes(param1,param2);
         _loc5_.touchable = false;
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
      
      protected function getTagRes(param1:IFormationIconV3, param2:FormationPetInfo) : GComponent
      {
         return UIPackage.createObject("aqcommonres/aqcommonres","ChallengeTagAssit").asCom;
      }
      
      override protected function callbackBeforeDispose() : void
      {
         this._customFormationData.setCurrentFormation(_formationPanelModel.currentFormationId,_formationPanelModel.currentFormationPlanId);
         this._customFormationData.cacheFormations();
         InteractUtil.applyCallback(this._customFormationData.updateFormationFun);
      }
   }
}

