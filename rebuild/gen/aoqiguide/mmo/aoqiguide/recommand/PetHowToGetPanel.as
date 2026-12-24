// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.recommand
{
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.aoqiguide.ui.PanelBase;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.petcollection.IPetCollection;
   
   public class PetHowToGetPanel extends PanelBase
   {
      
      private const CLS_NAME:String = "mmo.aoqiguide.PetHowToGetPanel_res";
      
      private var pdItem:PetDictionaryDataItem;
      
      public function PetHowToGetPanel(param1:int)
      {
         super(this.CLS_NAME);
         var _loc2_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         this.pdItem = _loc2_.getDataItemByRaceId(param1);
      }
      
      override protected function initPanel() : void
      {
         super.initPanel();
         var _loc1_:TextField = panel["txtPetName"];
         var _loc2_:TextField = panel["txtContext"];
         _loc1_.text = this.pdItem.orgName;
         _loc2_.text = this.pdItem.birthPlace;
         var _loc3_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         _loc3_.addPetDetails(panel,this.pdItem.raceId);
         var _loc4_:SimpleButton = panel["btnGo"];
         TipsManager.getInstance().removeTips(_loc4_);
         if(this.pdItem.sendPlace.length <= 0)
         {
            TipsManager.getInstance().addTips(_loc4_,"已绝版");
            DisplayUtil.applyGray(_loc4_);
         }
         else
         {
            DisplayUtil.clearFilters(_loc4_);
         }
         this.loadIcon();
         regClickListener("btnGo",this.onGo);
      }
      
      private function loadIcon() : void
      {
         var container:Sprite = null;
         container = panel["container"];
         while(container.numChildren >= 1)
         {
            container.removeChildAt(0);
         }
         ServiceContainer.instance.tryGetService(IPetIcon,function onGetService(param1:IPetIcon, param2:Object):void
         {
            var _loc3_:Sprite = null;
            _loc3_ = param1.getPetIcon(pdItem.raceId,PetIconType.FANG);
            _loc3_.scaleX = 1.7;
            _loc3_.scaleY = 1.7;
            container.addChild(_loc3_);
         });
      }
      
      private function onGo() : void
      {
         if(this.pdItem.sendPlace.length <= 0)
         {
            return;
         }
         dismiss();
         var _loc1_:IPetCollection = ServiceContainer.getService(IPetCollection);
         _loc1_.goToGetPet(this.pdItem.raceId);
      }
   }
}

