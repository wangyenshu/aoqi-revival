// REBUILT: the 2014 精灵背包 service (IPetPackage; the 2014 module is lost, see BagPanel). The bar's
// 精灵 button and the code of the game that opens the bag call it; the bag is shown on the app layer,
// centred above the control bar, and a second call closes it, as the 2014 button did.
package mmo.petpackage2014
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.petpackage.IPetPackage;
   import mmo.loader.layer.LayerManager;

   public class PetPackageService extends EventDispatcher implements IPetPackage
   {
      private var panel:BagPanel;

      public function PetPackageService()
      {
         super();
      }

      public function init() : void
      {
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function show(param1:int = 0, param2:int = -1, param3:int = -1, param4:int = -1) : void
      {
         if(this.panel != null && this.panel.parent != null)
         {
            this.panel.hide();
            return;
         }
         if(this.panel == null)
         {
            this.panel = new BagPanel();
         }
         this.panel.x = int((960 - BagPanel.W) / 2) + 20;
         this.panel.y = 150;
         LayerManager.getBaseApp().addChild(this.panel);
      }

      public function close() : void
      {
         if(this.panel != null)
         {
            this.panel.hide();
         }
      }

      public function healMyPets() : void
      {
         try
         {
            (ServiceContainer.getService(IPetDataService) as IPetDataService).healPetBatchFree();
         }
         catch(e:Error)
         {
         }
      }

      public function getKeepPetBriefInfo() : PetBriefInfo
      {
         try
         {
            var pets:Array = (ServiceContainer.getService(IPetDataService) as IPetDataService).getMyPets(0);
            return pets.length > 0 ? pets[0] as PetBriefInfo : null;
         }
         catch(e:Error)
         {
         }
         return null;
      }

      public function showWithChooseModule(param1:int, param2:int = 0) : void
      {
         this.show();
      }
   }
}
