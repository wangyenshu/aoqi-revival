// REBUILT: the 精灵仓库 service (IPetWarehouseService): the 小屋's 仓库 and the game's code that names
// the warehouse. The warehouse's 精灵 come from the server (PJXExtension 2_1_S: ns, es, rb, as the
// later module asks); one goes into the bag through the pet data service (sendPet2Package: 2_1_11).
package mmo.petwarehouse2014
{
   import com.fairygui.GComponent;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.common.AlignType;
   import mmo.common.dialog.NewDialog;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.PetDataType;
   import mmo.interfaces.petwarehouse.IPetWarehouseService;
   import mmo.interfaces.petwarehouse.PetWarehouseInfo;

   public class PetWarehouse2014 extends EventDispatcher implements IPetWarehouseService
   {
      public static const CMD_LIST:String = "2_1_S";

      private var panel:WarehousePanel;

      public function PetWarehouse2014()
      {
         super();
      }

      public function init() : void
      {
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function show() : void
      {
         var self:PetWarehouse2014 = this;
         this.loadLists(function(ns:Array, es:Array, rb:Array):void
         {
            if(self.panel == null)
            {
               self.panel = new WarehousePanel(self);
            }
            self.panel.setLists(ns, es, rb);
            if(self.panel.stage == null)
            {
               // (a panel taken off with the dialog that held it still has that parent)
               if(self.panel.parent != null)
               {
                  self.panel.parent.removeChild(self.panel);
               }
               ModalDialogManager.getInstance().addModalDialog(self.panel, AlignType.NONE, PanelEffect.NONE, true, int((960 - WarehousePanel.W) / 2), int((560 - WarehousePanel.H) / 2));
            }
         });
      }

      public function close() : void
      {
         if(this.panel != null)
         {
            this.panel.hide();
         }
      }

      /** The warehouse's three lists (PetWarehouseInfo): its 精灵, the 精英 ones, those to let go, to fn(ns, es, rb). */
      public function loadLists(fn:Function) : void
      {
         var got:Function = function(e:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener(CMD_LIST, got);
            var out:Array = [];
            for each(var k:String in ["ns", "es", "rb"])
            {
               var l:Array = [];
               for each(var o:Object in (e.params[k] as Array) || [])
               {
                  l.push(PetWarehouseInfo.parseInfo(o));
               }
               out.push(l);
            }
            fn(out[0], out[1], out[2]);
         };
         SocketClient.instance.addEventListener(CMD_LIST, got);
         SocketClient.instance.sendXtMessage("PJXExtension", CMD_LIST, {});
      }

      /** The warehouse's 精灵 (PetWarehouseInfo), to fn(list). */
      public function viewAllPetInWarehouse(param1:Function, param2:int = -1) : void
      {
         var fn:Function = param1;
         var got:Function = function(e:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener(CMD_LIST, got);
            var list:Array = [];
            for each(var k:String in ["ns", "es", "rb"])
            {
               for each(var o:Object in (e.params[k] as Array) || [])
               {
                  list.push(PetWarehouseInfo.parseInfo(o));
               }
            }
            if(fn != null)
            {
               fn(list);
            }
         };
         SocketClient.instance.addEventListener(CMD_LIST, got);
         SocketClient.instance.sendXtMessage("PJXExtension", CMD_LIST, {});
      }

      public function sendPetToPackage(param1:PetWarehouseInfo) : void
      {
         this.sendPetToPackageWithNoPanel(param1);
      }

      public function sendPetToPackageWithNoPanel(param1:PetWarehouseInfo) : void
      {
         try
         {
            var pets:IPetDataService = ServiceContainer.getService(IPetDataService) as IPetDataService;
            var kind:int = int(PetDataType.PK_PET);
            if(pets.getMyPets(kind).length >= pets.getPackCapacity())
            {
               NewDialog.showFailMessage("背包里已经有" + pets.getPackCapacity() + "只精灵了，先放一只进仓库吧。");
               return;
            }
            pets.sendPet2Package(param1.id, kind);
         }
         catch(e:Error)
         {
            NewDialog.showFailMessage("放入背包失败：" + e.message);
         }
      }

      public function getCommonPetHouseFreeTips() : Sprite
      {
         return new Sprite();
      }

      public function getCommonPetHouseFreeTipsG() : GComponent
      {
         return null;
      }
   }
}
