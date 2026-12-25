// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.view
{
   import mmo.common.aoqi.component.tab.NewTabHost;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.petcollectionv4.controller.Pcv4Controller;
   import mmo.petcollectionv4.model.Pcv4Behalf;
   import mmo.petcollectionv4.other.Pcv4Config;
   import mmo.petcollectionv4.other.Pcv4Const;
   import mmo.petcollectionv4.view.section.Pcv4ChooseList;
   import mmo.petcollectionv4.view.section.Pcv4ChooseListWithFilters;
   import mmo.petcollectionv4.view.section.Pcv4DetailPage;
   import mmo.petcollectionv4.view.section.Pcv4PetPage;
   import mmo.petcollectionv4.view.section.Pcv4PsychicsPage;
   import mmo.play.globalfunctions.forSvc;
   
   public class Pcv4MainPanel extends AQGPanel
   {
      
      private static const KEY_PHY_PRE:String = "petcollectionv4_phy";
      
      protected var _directionPage:int = -1;
      
      protected var _directionBehalf:Pcv4Behalf = null;
      
      private var _tabHost:NewTabHost;
      
      private var _chooseListPet:Pcv4ChooseList;
      
      private var _chooseListPsychics:Pcv4ChooseList;
      
      private var _usingPageIndex:int;
      
      private var _pagePet:Pcv4PetPage;
      
      private var _pagePsychics:Pcv4PsychicsPage;
      
      public function Pcv4MainPanel()
      {
         super(Pcv4Config.url("petcollectionv4_main"),Pcv4Config.cls("MainPanel"));
      }
      
      public function setDirection(param1:int, param2:Pcv4Behalf = null) : Pcv4MainPanel
      {
         this._directionPage = param1;
         this._directionBehalf = param2;
         return this;
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["~I~btnLinkPet"] = function(param1:int):void
         {
            onJumpChanged(Pcv4Const.PAGE_PET);
            _chooseListPet.selectRace(param1);
         };
         map["~I~btnJumpPet"] = function(param1:int):void
         {
            var race:int = param1;
            forSvc(IPetDictionaryDataService,function(param1:IPetDictionaryDataService):void
            {
               Pcv4Controller.instance().goToGetPet(param1.getDataItemByRaceId(race));
            });
         };
      }
      
      override protected function initBaseComponents() : void
      {
         super.initBaseComponents();
         this._chooseListPet = new Pcv4ChooseListWithFilters(getChildEx("spChooseListPet"),this.onChooseBehalf,Pcv4Controller.instance().getModel().getPetBehalves());
         this._chooseListPsychics = new Pcv4ChooseList(getChildEx("spChooseListPsychics"),this.onChooseBehalf,Pcv4Controller.instance().getModel().getPsychicsBehalves());
         this._pagePet = new Pcv4PetPage(getChildEx("spPagePet"));
         this._pagePsychics = new Pcv4PsychicsPage(getChildEx("spPagePsychics"));
         this.direct();
         this.redirect();
         this._usingPageIndex = -1;
         this._tabHost = new NewTabHost(getChildEx("spTabHost"),2,this._directionPage,this.onTabChanged);
         setText(["spSummary","txtProgress"],Pcv4Controller.instance().getModel().getSummaryNum() + "/" + Pcv4Controller.instance().getModel().getPetBehalves().length);
         setProgressBar(["spSummary","spProgress"],Math.ceil(100 * Pcv4Controller.instance().getModel().getSummaryNum() / Pcv4Controller.instance().getModel().getPetBehalves().length),100);
      }
      
      protected function direct() : void
      {
      }
      
      private function redirect() : void
      {
         if(this._directionPage < 0)
         {
            this._directionPage = Pcv4Const.PAGE_PET;
         }
      }
      
      private function onJumpChanged(param1:int) : void
      {
         this._tabHost.setSelected(param1);
      }
      
      private function onTabChanged(param1:int) : void
      {
         this._directionPage = param1;
         this.changePage(this._directionPage);
      }
      
      private function changePage(param1:int, param2:Boolean = true) : void
      {
         if(this._usingPageIndex == param1)
         {
            return;
         }
         this._usingPageIndex = param1;
         setFrame("",this._usingPageIndex + 1);
         this._chooseListPet.setVisible(this._usingPageIndex == Pcv4Const.PAGE_PET);
         this._pagePet.setVisible(this._usingPageIndex == Pcv4Const.PAGE_PET);
         this._chooseListPsychics.setVisible(this._usingPageIndex == Pcv4Const.PAGE_PSYCHICS);
         this._pagePsychics.setVisible(this._usingPageIndex == Pcv4Const.PAGE_PSYCHICS);
         if(param2 && !this.getCurrentPage().hasInited())
         {
            this.getCurrentList().link(this._directionBehalf);
            this._directionBehalf = null;
         }
         setVisible("spSummary",this._usingPageIndex == Pcv4Const.PAGE_PET);
      }
      
      private function getCurrentList() : Pcv4ChooseList
      {
         if(this._usingPageIndex == Pcv4Const.PAGE_PET)
         {
            return this._chooseListPet;
         }
         if(this._usingPageIndex == Pcv4Const.PAGE_PSYCHICS)
         {
            return this._chooseListPsychics;
         }
         throw new Error("invalid page index");
      }
      
      private function getCurrentPage() : Pcv4DetailPage
      {
         if(this._usingPageIndex == Pcv4Const.PAGE_PET)
         {
            return this._pagePet;
         }
         if(this._usingPageIndex == Pcv4Const.PAGE_PSYCHICS)
         {
            return this._pagePsychics;
         }
         throw new Error("invalid page index");
      }
      
      private function onChooseBehalf(param1:Pcv4Behalf) : void
      {
         this.getCurrentPage().changeBehalf(param1);
      }
      
      override protected function onClickClose() : void
      {
         LocalStore.setValue(KEY_PHY_PRE,this._usingPageIndex == Pcv4Const.PAGE_PSYCHICS,UserInfo.userName);
         super.onClickClose();
      }
      
      override public function dispose() : void
      {
         if(Boolean(this._chooseListPet))
         {
            this._chooseListPet.dispose();
            this._chooseListPet = null;
         }
         if(Boolean(this._chooseListPsychics))
         {
            this._chooseListPsychics.dispose();
            this._chooseListPsychics = null;
         }
         if(Boolean(this._pagePet))
         {
            this._pagePet.dispose();
            this._pagePet = null;
         }
         if(Boolean(this._pagePsychics))
         {
            this._pagePsychics.dispose();
            this._pagePsychics = null;
         }
         this._tabHost = null;
         this._directionBehalf = null;
         super.dispose();
      }
   }
}

