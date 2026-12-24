// REVIVAL: a stand-in written by tools/gen_standins.py: the 精灵 dragons of the battle screen came after 2014: none
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.petdragon.IPetDragonService;
   import mmo.interfaces.petdragon.PetDragonDefine;
   import mmo.interfaces.petdragon.PetDragonInfo;
   import mmo.interfaces.petdragon.PetDragonLevelDefine;

   public class PetDragonService2014 extends EventDispatcher implements IPetDragonService
   {
      public function PetDragonService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showMainPanel() : void
      {
      }

      public function showWarehousePanel() : void
      {
      }

      public function showChooseDragonPanel(param1:Function = null, param2:String = null) : void
      {
         if(param1 != null)
         {
            try
            {
               param1();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function handGainPetDragonCmd(param1:Boolean = false) : void
      {
      }

      public function enterDragonTemple(param1:String, param2:String = null) : void
      {
      }

      public function getMyPetDragonByDragonId(param1:int) : PetDragonInfo
      {
         return null;
      }

      public function getAllMyPetDragons() : Array
      {
         return [];
      }

      public function getAllMyWarehousePetDragons() : Array
      {
         return [];
      }

      public function getAllMyMarketPetDragons() : Array
      {
         return [];
      }

      public function getMyDisplayPetDragon() : PetDragonInfo
      {
         return null;
      }

      public function showPlayerDragon(param1:String, param2:PetDragonInfo, param3:String = "") : void
      {
      }

      public function getDisplayPetDragonByUserName(param1:String, param2:Function = null) : void
      {
         if(param2 != null)
         {
            try
            {
               param2();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function getPetDragonDefine(param1:int) : PetDragonDefine
      {
         return null;
      }

      public function getPetDragonLevelDefine(param1:int, param2:int) : PetDragonLevelDefine
      {
         return null;
      }

      public function loadPetDragonIcon(param1:int, param2:int, param3:Sprite, param4:Boolean = false, param5:Boolean = true) : void
      {
      }

      public function loadPetDragonIconByInfo(param1:PetDragonInfo, param2:int, param3:Sprite, param4:Sprite = null, param5:Sprite = null, param6:Boolean = true) : void
      {
      }
   }
}
