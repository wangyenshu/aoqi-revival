// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.recommand
{
   import mmo.aoqiguide.ui.PanelBase;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class PetHowToGetPanel2 extends PanelBase
   {
      
      private const CLS_NAME:String = "mmo.aoqiguide.PetHowToGetPanel2_res";
      
      private var raceId:int;
      
      private var targetRaceId:int;
      
      public function PetHowToGetPanel2(param1:int, param2:int)
      {
         super(this.CLS_NAME);
         this.raceId = param1;
         this.targetRaceId = param2;
      }
      
      override protected function initPanel() : void
      {
         super.initPanel();
         var _loc1_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         var _loc2_:PetDictionaryDataItem = _loc1_.getDataItemByRaceId(this.raceId);
         var _loc3_:PetDictionaryDataItem = _loc1_.getDataItemByRaceId(this.targetRaceId);
         new PetInfoItem(_loc2_,panel["mcPetInfo0"],0);
         new PetInfoItem(_loc3_,panel["mcPetInfo1"],1);
      }
   }
}

import flash.display.SimpleButton;
import flash.display.Sprite;
import mmo.common.DisplayUtil;
import mmo.common.utils.panel.helper.ClickHelper;
import mmo.common.utils.panel.modaldialog.ModalDialogManager;
import mmo.common.utils.tips.TipsManager;
import mmo.interfaces.ServiceContainer;
import mmo.interfaces.interacthelper.IInteractHelper;
import mmo.interfaces.pet.data.PetDictionaryDataItem;
import mmo.interfaces.pet.peticon.IPetIcon;
import mmo.interfaces.pet.peticon.PetIconType;
import mmo.interfaces.petcollection.IPetCollection;
import mmo.interfaces.scene.SceneNames;
import mmo.play.scene.SceneManager;

class PetInfoItem
{
   
   public function PetInfoItem(param1:PetDictionaryDataItem, param2:Sprite, param3:int)
   {
      var interactHelper:IInteractHelper;
      var btnGo:SimpleButton;
      var clickHelper:ClickHelper;
      var petContainer:Sprite = null;
      var pdItem:PetDictionaryDataItem = param1;
      var container:Sprite = param2;
      var type:int = param3;
      super();
      container["txtPetName"].text = pdItem.orgName;
      container["txtContext"].text = pdItem.birthPlace;
      petContainer = container["petContainer"];
      while(petContainer.numChildren >= 1)
      {
         petContainer.removeChildAt(0);
      }
      ServiceContainer.instance.tryGetService(IPetIcon,function onGetService(param1:IPetIcon, param2:Object):void
      {
         var _loc3_:Sprite = null;
         _loc3_ = param1.getPetIcon(pdItem.raceId,PetIconType.FANG);
         _loc3_.scaleX = 1.7;
         _loc3_.scaleY = 1.7;
         petContainer.addChild(_loc3_);
      });
      interactHelper = ServiceContainer.getService(IInteractHelper);
      interactHelper.addPetDetails(container["spAttributes"],pdItem.raceId);
      btnGo = container["btnGo"];
      TipsManager.getInstance().removeTips(btnGo);
      if(pdItem.sendPlace.length <= 0)
      {
         TipsManager.getInstance().addTips(btnGo,"已绝版");
         DisplayUtil.applyGray(btnGo);
      }
      else
      {
         DisplayUtil.clearFilters(btnGo);
      }
      clickHelper = new ClickHelper(container);
      clickHelper.regClickFunc("btnGo",function():*
      {
         var _loc1_:IPetCollection = null;
         if(pdItem.sendPlace.length <= 0)
         {
            return;
         }
         ModalDialogManager.getInstance().clearAll();
         if(type == 1)
         {
            SceneManager.getInstance().loadScene(SceneNames.HERO_PALACE);
         }
         else
         {
            _loc1_ = ServiceContainer.getService(IPetCollection);
            _loc1_.goToGetPet(pdItem.raceId);
         }
      });
   }
}
