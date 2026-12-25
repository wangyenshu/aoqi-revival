// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.view.section
{
   import com.fairygui.GButton;
   import com.fairygui.GComponent;
   import com.fairygui.GList;
   import mmo.common.icon.PetMarkIcon;
   import mmo.interfaces.configureformation.IConfigureFormation;
   import mmo.interfaces.formation.FormationBase;
   import mmo.interfaces.formation.FormationImageParams;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.relation.IRelationService;
   import mmo.petcollectionv4.controller.Pcv4Controller;
   import mmo.petcollectionv4.model.Pcv4Behalf;
   import mmo.petcollectionv4.other.Pcv4Psychics;
   import mmo.petcollectionv4.other.Pcv4Util;
   import mmo.play.compatible.H5;
   import mmo.play.globalfunctions.forSvc;
   
   public class Pcv4PsychicsPage extends Pcv4DetailPage
   {
      
      private var _psychics:Pcv4Psychics;
      
      public function Pcv4PsychicsPage(param1:GComponent)
      {
         super(param1);
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["btnGoGet"] = function():void
         {
            Pcv4Controller.instance().goToGetPet(pddi,"该精灵已经绝版了喔！");
         };
         map["btnRelation"] = function():void
         {
            forSvc(IRelationService,function(param1:IRelationService):void
            {
               param1.showPetTeamListPanel(pddi.raceId);
            });
         };
         map["btnSecTab_0"] = function():void
         {
            addExtraTips();
         };
      }
      
      override protected function doChange(param1:Pcv4Behalf) : void
      {
         super.doChange(param1);
         this._psychics = Pcv4Psychics.valueOfRaceId(param1.raceId);
      }
      
      override protected function updatePage() : void
      {
         super.updatePage();
         res.setText("spDescBoard.txtDescription",this._psychics.description);
         res.setEnabled("spDescBoard.btnGoGet",!_model.hasGotPet(pddi.raceId),"已获得" + pddi.orgName);
         Pcv4Util.setPetIconLarge(res.getChild("spContainerLarge"),pddi.raceId);
         this.updateGroupList();
         this.updateFormation();
      }
      
      private function updateGroupList() : void
      {
         var list:GList = null;
         list = res.getChild("spList").asList;
         list.removeChildren();
         this._psychics.relativesC.forEachGroup(function(param1:String, param2:String, param3:Array):void
         {
            var iconsList:GList = null;
            var title:String = param1;
            var hint:String = param2;
            var pets:Array = param3;
            var group:GComponent = list.addItem().asCom;
            res.setText([group,"txtTitle"],title);
            res.setVisible([group,"btnHint"],hint != "");
            res.setTips([group,"btnHint"],{
               "title":"",
               "content":hint
            });
            iconsList = res.getChild([group,"spList"]).asList;
            iconsList.removeChildren();
            pets.forEach(function(param1:int, ... rest):void
            {
               var race:int = param1;
               var _:Array = rest;
               var icon:GButton = iconsList.addItem().asButton;
               Pcv4Util.setPetIcon(res.getChild([icon,"spContainer"]),Pcv4Util.isRevealed(race) ? race : 0);
               res.setEnabled([icon,"spContainer"],Pcv4Util.isRevealed(race) && Pcv4Controller.instance().getModel().hasGotPet(race));
               if(Pcv4Util.isRevealed(race))
               {
                  if(!_model.hasGotPet(race))
                  {
                     icon.name = "btnJumpPet_" + race;
                  }
                  H5.call(function():void
                  {
                  },function():void
                  {
                  });
                  PetMarkIcon.setPetOrSkinQualitieIcon(res.getChild([icon,"spQuality"]),race,0.75);
               }
            });
            iconsList.resizeToFit();
         });
      }
      
      private function addExtraTips() : void
      {
         var list:GList = null;
         list = res.getChild("spList").asList;
         var i:int = 0;
         this._psychics.relativesC.forEachGroup(function(param1:String, param2:String, param3:Array):void
         {
            var _loc4_:GComponent = list.getChildAt(i++).asCom;
            res.setVisible([_loc4_,"btnHint"],param2 != "");
            res.setTips([_loc4_,"btnHint"],{
               "title":"",
               "content":param2
            });
         });
      }
      
      private function updateFormation() : void
      {
         res.setText(["spFormation","txtDesc"],this._psychics.formDesc);
         res.setVisible(["spFormation","btnCopy"],false);
         forSvc(IConfigureFormation,function(param1:IConfigureFormation):void
         {
            setFormation(res.getChild(["spFormation","spFormContainer"]),param1.getFormationObjByTeamId(_psychics.formId));
         });
      }
      
      final protected function setFormation(param1:GComponent, param2:Object) : void
      {
         var formationBase:FormationBase;
         var params:FormationImageParams;
         var formationSvc:IFormationService;
         var formCon:GComponent = param1;
         var formationObject:Object = param2;
         formationObject["pets"].forEach(function(param1:*, ... rest):void
         {
            if(!_model.hasGotPet(param1.r))
            {
               param1.chp = 0;
            }
         });
         formationBase = FormationBase.create(formationObject);
         params = new FormationImageParams();
         params.formation = formationBase;
         params.container = this.findImageContainer(formCon);
         params.isWithTips = false;
         params.isOnlyContainer = true;
         params.isClearContainer = true;
         params.needHpGray = true;
         params.clickHandler = this.onClick;
         formationSvc = forSvc(IFormationService);
         formationSvc.getFormationImageByParam(params);
      }
      
      private function findImageContainer(param1:GComponent) : GComponent
      {
         return this.differContainer(param1);
      }
      
      private function differContainer(param1:GComponent) : GComponent
      {
         var _loc2_:GComponent = res.getChild([param1,"spAdaptingFormContainer"]);
         if(Boolean(_loc2_))
         {
            return _loc2_;
         }
         _loc2_ = new GComponent();
         var _loc3_:Number = Math.min(param1.width / 280,param1.height / 320);
         _loc2_.setScale(_loc3_,_loc3_);
         _loc2_.x = param1.width / 2;
         _loc2_.y = param1.height * (280 / 320);
         _loc2_.name = "spAdaptingFormContainer";
         param1.addChild(_loc2_);
         return _loc2_;
      }
      
      private function onClick(param1:int) : void
      {
         var index:int = param1;
         forSvc(IConfigureFormation,function(param1:IConfigureFormation):void
         {
            var _loc2_:FormationBase = FormationBase.create(param1.getFormationObjByTeamId(_psychics.formId));
            var _loc3_:int = int(_loc2_.getPetById(_loc2_.getPetIdOnLoca(index)).r);
            var _loc4_:IPetDictionaryDataService = forSvc(IPetDictionaryDataService);
            var _loc5_:PetDictionaryDataItem = _loc4_.getDataItemByRaceId(_loc3_);
            Pcv4Controller.instance().goToGetPet(_loc5_);
         });
      }
      
      override public function dispose() : void
      {
         this._psychics = null;
         super.dispose();
      }
   }
}

