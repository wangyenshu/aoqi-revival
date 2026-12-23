// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component
{
   import com.adobe.utils.StringUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.core.AQPanel;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.formation.Formation;
   import mmo.interfaces.formation.FormationBase;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.formationpanel.FormationPanelModelEvent;
   import mmo.interfaces.formationpanelv2.FormationAbstractCollection;
   import mmo.interfaces.formationpanelv2.FormationPanelComponentType;
   import mmo.interfaces.formationpanelv2.FormationPanelParam;
   import mmo.interfaces.formationpanelv2.IFormationPanelServiceV2;
   import mmo.interfaces.formationpanelv2.icon.FormationIconConf;
   import mmo.play.dialog.InteractUtil;
   
   public class AQFormationPanel extends AQPanel
   {
      
      protected var _componentType:FormationPanelComponentType;
      
      protected var _componentConfArr:Array;
      
      protected var _formationPanelSvcV2:IFormationPanelServiceV2;
      
      protected var _collection:FormationAbstractCollection;
      
      protected var _panelParam:FormationPanelParam;
      
      protected var _onPanelParamInited:Function;
      
      private var _clickCloseHandler:Function;
      
      public function AQFormationPanel(param1:* = null, param2:String = "")
      {
         var _loc3_:* = param1 is String && Boolean(StringUtil.isNullOrEmpty(param1)) || param1 == null ? new MovieClip() : param1;
         super(_loc3_,param2,true);
      }
      
      public static function createPanel(param1:FormationPanelParam = null, param2:Function = null, param3:Array = null, param4:FormationPanelComponentType = null) : AQFormationPanel
      {
         var _loc5_:AQFormationPanel = new AQFormationPanel();
         _loc5_._panelParam = param1;
         _loc5_._componentType = param4;
         _loc5_._componentConfArr = param3;
         _loc5_._clickCloseHandler = param2;
         return _loc5_;
      }
      
      public static function autoShow(param1:ApplicationDomain, param2:FormationPanelParam = null, param3:Function = null, param4:Array = null, param5:FormationPanelComponentType = null) : void
      {
         AQFormationPanel.createPanel(param2,param3,param4,param5).show(param1);
      }
      
      final override protected function set enabledThrowError(param1:Boolean) : void
      {
         throw new Error("can\'t set enabledThrowError");
      }
      
      override protected function beforeAddToStage() : void
      {
         this.initFormation();
         addToStage();
      }
      
      protected function getFormationContainer() : Sprite
      {
         var _loc1_:Sprite = getChild("spFormation");
         return _loc1_ == null ? res : _loc1_;
      }
      
      override protected function onClickClose() : void
      {
         InteractUtil.applyCallback(this._clickCloseHandler,[this._collection]);
         super.onClickClose();
      }
      
      protected function getComponentType() : FormationPanelComponentType
      {
         return this._componentType == null ? FormationPanelComponentType.ALL : this._componentType;
      }
      
      protected function getComponentConf() : Array
      {
         if(Boolean(this._componentConfArr))
         {
            return this._componentConfArr;
         }
         var _loc1_:FormationIconConf = new FormationIconConf();
         return [_loc1_];
      }
      
      protected function beforeInitFormation() : void
      {
         this._panelParam == null && (this._panelParam = new FormationPanelParam());
      }
      
      private function checkParam() : void
      {
         var formationSvc:IFormationService = ServiceContainer.getService(IFormationService);
         if(this._panelParam.formationList == null || this._panelParam.formationList.length <= 0)
         {
            this._panelParam.formationList = formationSvc.getMyStudyedFormations();
            this._panelParam.currentFormationId = formationSvc.getCurrentFormationId();
            if(this._panelParam.formationList.every(function(param1:Formation, ... rest):Boolean
            {
               return param1.id != _panelParam.currentFormationId;
            }))
            {
               this._panelParam.currentFormationId = this._panelParam.formationList[0].id;
            }
         }
         if(this._panelParam.petList == null)
         {
            this._panelParam.petList = this.getMyPetList;
         }
      }
      
      protected function getMyPetList() : Array
      {
         return FormationBase.getMyPets();
      }
      
      protected function initFormation() : void
      {
         var spFormation:Sprite = null;
         this.beforeInitFormation();
         this.checkParam();
         if(this._onPanelParamInited != null)
         {
            this._onPanelParamInited(this._panelParam);
         }
         spFormation = this.getFormationContainer();
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(IFormationPanelServiceV2,function(param1:IFormationPanelServiceV2, param2:Object):void
         {
            var formatoinPanelService:IFormationPanelServiceV2 = param1;
            var params:Object = param2;
            ProgressFullSprite.close();
            _formationPanelSvcV2 = formatoinPanelService;
            _formationPanelSvcV2.showComponent(_panelParam,getComponentType(),function(param1:FormationAbstractCollection):void
            {
               _collection = param1;
               bind(_collection.model,FormationPanelModelEvent.CURRENT_FORMATIONID_UPDATE,onCurrentFormaitonIdUpdate);
               bind(_collection.model,FormationPanelModelEvent.FORMATION_LIST_UPDATE,onFormaitonListUpdate);
               bind(_collection.model,FormationPanelModelEvent.PACKAGE_PET_PAGE_CHANGED,onPackPageChange);
               bind(_collection.model,FormationPanelModelEvent.FORMATION_BEFORE_SAVE_PET_SERIES,beforeSavePetSeries);
               spFormation.addChild(_collection);
               afterCollectionInit();
            },getComponentConf());
         });
      }
      
      protected function afterCollectionInit() : void
      {
      }
      
      protected function onCurrentFormaitonIdUpdate(param1:FormationPanelModelEvent) : void
      {
      }
      
      protected function onFormaitonListUpdate(param1:FormationPanelModelEvent) : void
      {
      }
      
      protected function onPackPageChange(param1:FormationPanelModelEvent) : void
      {
      }
      
      protected function beforeSavePetSeries(param1:FormationPanelModelEvent) : void
      {
      }
      
      override protected function dispose() : void
      {
         super.dispose();
         this._collection.dispose();
      }
   }
}

