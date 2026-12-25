// REBUILT: the 精灵图鉴 service (IPetCollection; the 2012–2014 module is lost). The top bar's 精灵图鉴
// icon and the game's code that names the 图鉴 call it. Which 精灵 the player has had comes from the
// server (PJXExtension 2_35_0: rids, as the later module asks); the 精灵 listed are those of
// 2012–2015 (Races) found in the pet dictionary.
package mmo.petcollection2014
{
   import flash.display.InteractiveObject;
   import flash.events.EventDispatcher;
   import flash.utils.Dictionary;
   import mmo.common.AlignType;
   import mmo.common.dialog.NewDialog;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.interfaces.petcollection.IPetCollectionPsychics;
   import mmo.interfaces.petcollection.IPetRaceFilter;

   public class PetCollection extends EventDispatcher implements IPetCollection
   {
      public static const CMD_GET:String = "2_35_0";

      private var had:Dictionary = new Dictionary();
      private var loaded:Boolean = false;
      private var waiting:Array = [];
      private var panel:BookPanel;

      public function PetCollection()
      {
         super();
      }

      public function init() : void
      {
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      /** Asks the server which 精灵 the player has had, then calls fn. */
      public function ensureDataInited(param1:Function) : void
      {
         if(param1 != null)
         {
            this.waiting.push(param1);
         }
         if(this.waiting.length > 1)
         {
            return;
         }
         var self:PetCollection = this;
         var got:Function = function(e:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener(CMD_GET, got);
            self.had = new Dictionary();
            for each(var id:* in (e.params.rids as Array) || [])
            {
               self.had[int(id)] = true;
            }
            self.loaded = true;
            var calls:Array = self.waiting;
            self.waiting = [];
            for each(var fn:Function in calls)
            {
               try
               {
                  fn();
               }
               catch(err:Error)
               {
               }
            }
         };
         SocketClient.instance.addEventListener(CMD_GET, got);
         SocketClient.instance.sendXtMessage("PJXExtension", CMD_GET, {});
      }

      public function showPetCollectionPanel(param1:int = 0) : void
      {
         var self:PetCollection = this;
         this.ensureDataInited(function():void
         {
            if(self.panel == null)
            {
               self.panel = new BookPanel(self);
            }
            if(self.panel.parent != null)
            {
               self.panel.refresh();
               return;
            }
            self.panel.refresh();
            ModalDialogManager.getInstance().addModalDialog(self.panel, AlignType.NONE, PanelEffect.NONE, true, int((960 - BookPanel.W) / 2), 52);
         });
      }

      public function showBonusPanel() : void
      {
         this.showPetCollectionPanel();
      }

      public function showPsychicsPanel() : void
      {
         this.showPetCollectionPanel();
      }

      public function hasGotPet(param1:int) : Boolean
      {
         return this.had[param1] == true;
      }

      public function addPetAttributeTips(param1:int, param2:InteractiveObject) : void
      {
      }

      /** Where the 精灵 is to be had (its dictionary page's 获得方式), or msg. */
      public function goToGetPet(param1:int, param2:String = "该精灵已经绝版了喔！") : void
      {
         var item:PetDictionaryDataItem = null;
         try
         {
            item = (ServiceContainer.getService(IPetDictionaryDataService) as IPetDictionaryDataService).getDataItemByRaceId(param1);
         }
         catch(e:Error)
         {
         }
         var where:String = item != null ? BookPanel.plain(item.sendPlace) : "";
         NewDialog.showMessage(where != "" ? where : param2);
      }

      public function getMaxZDL(param1:PetDictionaryDataItem) : int
      {
         return 0;
      }

      public function getPetRaceFilter(param1:*, param2:Function) : IPetRaceFilter
      {
         return null;
      }

      public function getAllPsychics() : Vector.<IPetCollectionPsychics>
      {
         return new Vector.<IPetCollectionPsychics>();
      }
   }
}
