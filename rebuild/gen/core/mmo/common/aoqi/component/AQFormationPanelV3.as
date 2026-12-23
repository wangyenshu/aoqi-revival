// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component
{
   import mmo.interfaces.formation.FormationBase;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.formationpanelv3.FormationPanelParamV3;
   import mmo.interfaces.formationpanelv3.IFormationPanelModelV3;
   import mmo.interfaces.formationpanelv3.IFormationPanelServiceV3;
   import mmo.loader.CompactDomain;
   import mmo.play.globalfunctions.forSvc;
   
   public class AQFormationPanelV3
   {
      
      protected var _formationSvc:IFormationService;
      
      protected var _formationPanelSvcV3:IFormationPanelServiceV3;
      
      protected var _formationPanelModel:IFormationPanelModelV3;
      
      protected var _panelParam:FormationPanelParamV3;
      
      public function AQFormationPanelV3()
      {
         super();
      }
      
      protected function initParams() : void
      {
         this._panelParam.petList = this.getMyPetList;
         this._panelParam.formationList = this._formationSvc.getFormationsAvailable();
         this._panelParam.currentFormationId = this._formationSvc.getCurrentFormationId();
         this._panelParam.currentFormationPlanId = this._formationSvc.getCurrentFormationPlanId();
         this._panelParam.callbackBeforeDispose = this.callbackBeforeDispose;
         this._panelParam.showing_ride = true;
      }
      
      public function show(param1:CompactDomain = null) : void
      {
         var domain:CompactDomain = param1;
         forSvc([IFormationService,IFormationPanelServiceV3],function():void
         {
            _formationSvc = forSvc(IFormationService);
            _formationPanelSvcV3 = forSvc(IFormationPanelServiceV3);
            _panelParam = new FormationPanelParamV3();
            initParams();
            domain = Boolean(domain) ? domain : CompactDomain.getNewTempDomain();
            _panelParam.domain = domain;
            _formationPanelSvcV3.showPanel(_panelParam,callbackWithModel,function(param1:*):*
            {
               afterShow();
               afterShowGetRes(param1);
            });
         });
      }
      
      protected function callbackWithModel(param1:IFormationPanelModelV3) : void
      {
         this._formationPanelModel = param1;
      }
      
      protected function afterShowGetRes(param1:*) : void
      {
      }
      
      protected function afterShow() : void
      {
      }
      
      protected function callbackBeforeDispose() : void
      {
      }
      
      protected function saveFormationChanged() : void
      {
         if(this._formationSvc.getCurrentFormationId() != this._formationPanelModel.currentFormationId || this._formationSvc.getCurrentFormationPlanId() != this._formationPanelModel.currentFormationPlanId)
         {
            this._formationSvc.changeFormation(this._formationPanelModel.currentFormationId,this._formationPanelModel.currentFormationPlanId);
         }
         else
         {
            this._formationSvc.updateServerData();
         }
      }
      
      protected function getMyPetList() : Array
      {
         return FormationBase.getMyPets();
      }
   }
}

