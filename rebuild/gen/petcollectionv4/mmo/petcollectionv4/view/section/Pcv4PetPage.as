// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.view.section
{
   import com.fairygui.GButton;
   import com.fairygui.GComponent;
   import com.fairygui.GList;
   import com.greensock.TweenLite;
   import mmo.common.helper.ActUtil;
   import mmo.common.icon.PetMarkIcon;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.pet.tiebaservice.ITiebaService;
   import mmo.petcollectionv4.controller.Pcv4Controller;
   import mmo.petcollectionv4.model.Pcv4Behalf;
   import mmo.petcollectionv4.other.Pcv4Psychics;
   import mmo.petcollectionv4.other.Pcv4Util;
   import mmo.play.compatible.H5;
   import mmo.play.globalfunctions.forSvc;
   
   public class Pcv4PetPage extends Pcv4DetailPage
   {
      
      private static const ICON_URL:String = "ui://petcollectionv4/petcollectionv4_main/EvolLinkBox";
      
      private static const ARROW_URL:String = "ui://petcollectionv4/petcollectionv4_main/EvolLinkArrow";
      
      private var _markPsyLocation:Number;
      
      private var _expanded:Boolean;
      
      private var _tl:TweenLite;
      
      public function Pcv4PetPage(param1:GComponent)
      {
         super(param1);
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this._markPsyLocation = this.lanePsy.x;
         this._expanded = false;
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["btnGoGet"] = function():void
         {
            Pcv4Controller.instance().goToGetPet(pddi,"该精灵已经绝版了喔！");
         };
         map["btnTieba"] = function():void
         {
            forSvc(ITiebaService,function(param1:ITiebaService):void
            {
               param1.showPetCommentsPanel(pddi.raceId);
            });
         };
         map["btnPsyExpand"] = function():void
         {
            expandPsyLane();
         };
         map["btnPsyCollapse"] = function():void
         {
            collapsePsyLane();
         };
         map["btnDebugInsert"] = function():void
         {
            ActUtil.interactHelper.sendXtMsgWithCallback("MaterialExtension","3_10001",null,{"param":"100:" + pddi.raceId + ":1"},false);
         };
      }
      
      override protected function doChange(param1:Pcv4Behalf) : void
      {
         super.doChange(param1);
         if(Boolean(this._tl))
         {
            this._tl.kill();
         }
      }
      
      override protected function updatePage() : void
      {
         super.updatePage();
         Pcv4Util.setPetIconLarge(res.getChild("spContainerLarge"),pddi.raceId);
         PetMarkIcon.setPetOrSkinQualitieIcon(res.getChild(["spQuality"]),pddi.raceId);
         PetMarkIcon.setMarkIcon(res.getChild(["spEra"]),pddi.raceId);
         res.setText("txtName",pddi.orgName);
         res.setText("txtBattlePower",Pcv4Util.calMaxBattlePower(pddi));
         res.setGTextVar("txtBattlePowerT","X",Pcv4Util.calMaxBattlePower(pddi).toString());
         Pcv4Util.setAttributeIcon(res.getChild("spAttribute"),pddi.attribute1);
         Pcv4Util.setJobIcon(res.getChild("spJob"),pddi.jobs,[pddi.secondaryJob]);
         var _loc1_:Number = 640 / 560;
         res.setScale("spSkill",_loc1_,_loc1_);
         ActUtil.interactHelper.addNewSkillIcon(res.getChild("spSkill").displayObject,pddi.raceId);
         res.setText("txtGetWay",pddi.birthPlace);
         res.setVisible("btnGoGet",!behalf.outOfPrint);
         this.updateSideStory();
         this.updateSidePsychics();
         res.setText(["txtRace"],ActUtil.isDebug() ? pddi.raceId : "");
         res.setVisible(["btnDebugInsert"],ActUtil.isDebug());
         ActUtil.petDataService.addSkillExtTipsAuto(res.getChild("btnSkillExt"),pddi.raceId);
      }
      
      private function updateSideStory() : void
      {
         var allRaces:Array;
         var index:int;
         var list:GList = null;
         var board:String = "spSideStory";
         res.setText([board,"spText","txtName"],pddi.orgName);
         res.setText([board,"spText","txtWeight"],pddi.weight);
         res.setText([board,"spText","txtHeight"],pddi.height);
         res.setText([board,"spText","txtHobby"],pddi.favour);
         res.setText([board,"spText","spStory","txtStory"],pddi.desc);
         list = res.getChild([board,"listEvol"]);
         allRaces = Pcv4Util.getEvolLink(pddi.raceId);
         allRaces = allRaces.filter(function(param1:int, ... rest):Boolean
         {
            return ActUtil.petDictionaryDataService.getDataItemByRaceId(param1) != null;
         });
         list.removeChildren();
         allRaces.forEach(function(param1:int, param2:int, ... rest):void
         {
            var icon:GButton = null;
            var race:int = param1;
            var index:int = param2;
            var _:Array = rest;
            if(index != 0)
            {
               list.addItem(ARROW_URL);
            }
            icon = list.addItem(ICON_URL).asButton;
            icon.name = "btnLinkPet_" + race;
            Pcv4Util.setPetIconRound(icon.getChild("spIcon").asCom,race);
            PetMarkIcon.setMarkPetInfoIconFlag(icon.getChild("spTag").asCom,race,1,true);
            res.setVisible([icon,"spCurrent"],race == pddi.raceId);
            H5.call(function():void
            {
            },function():void
            {
               TipsManager.getInstance().addTips(icon,ActUtil.getPetNameByRaceId(race));
            });
         });
         index = allRaces.indexOf(pddi.raceId);
         list.scrollToView(index * 2);
      }
      
      private function updateSidePsychics() : void
      {
         var list:GList = null;
         var allRelatedPsychics:Array = [];
         if(!pddi.isPsychicser())
         {
            allRelatedPsychics = Pcv4Psychics.valuesOfPetRaceId(pddi.raceId);
         }
         res.setVisible(this.lanePsy,allRelatedPsychics.length > 0);
         list = res.getChild([this.lanePsy,"list"]);
         list.removeChildren();
         allRelatedPsychics.forEach(function(param1:Pcv4Psychics, ... rest):void
         {
            var btn:GButton = null;
            var p:Pcv4Psychics = param1;
            var _:Array = rest;
            btn = list.addItem().asButton;
            btn.name = "btnLinkPet_" + p.raceId;
            Pcv4Util.setPetIcon(res.getChild([btn,"spContainer"]),p.raceId);
            res.setEnabled([btn,"spContainer"],Pcv4Controller.instance().getModel().hasGotPet(p.raceId));
            H5.call(function():void
            {
            },function():void
            {
               TipsManager.getInstance().addTips(btn,ActUtil.getPetNameByRaceId(p.raceId));
            });
         });
         list.resizeToFit();
         if(this._expanded)
         {
            this.expandPsyLane();
         }
         res.setVisible([this.lanePsy,"btn"],allRelatedPsychics.length > 1);
      }
      
      private function get lanePsy() : GComponent
      {
         return res.getChild("spLanePsy").asCom;
      }
      
      private function onPsyRight() : Boolean
      {
         return this.lanePsy.x >= this._markPsyLocation;
      }
      
      private function expandPsyLane() : void
      {
         var descX:Number;
         if(Boolean(this._tl))
         {
            this._tl.kill();
         }
         this._expanded = true;
         descX = res.getChild("").width - this.lanePsy.width + 20;
         this._tl = TweenLite.to(this.lanePsy,1,{
            "x":Math.min(descX,this._markPsyLocation),
            "onComplete":function():void
            {
               res.setFrame([lanePsy,"btn"],2);
            }
         });
      }
      
      private function collapsePsyLane() : void
      {
         if(Boolean(this._tl))
         {
            this._tl.kill();
         }
         this._expanded = false;
         this._tl = TweenLite.to(this.lanePsy,0.5,{
            "x":this._markPsyLocation,
            "onComplete":function():void
            {
               res.setFrame([lanePsy,"btn"],1);
            }
         });
      }
      
      override public function dispose() : void
      {
         if(Boolean(this._tl))
         {
            this._tl.kill();
            this._tl = null;
         }
         super.dispose();
      }
   }
}

