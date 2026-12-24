// REVIVAL: a stand-in written by tools/gen_standins.py: 源兽 (精灵 equipment) came after 2014: none; the 精灵 bag's panel asks for it
package mmo.revival.standin
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.equipment4pet.EInfo;
   import mmo.interfaces.equipment4pet.Equipment4Pet;
   import mmo.interfaces.equipment4pet.IEquipment4PetService;
   import mmo.interfaces.formation.FormationPetInfo;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetBriefInfo;

   public class Equipment4PetService2014 extends EventDispatcher implements IEquipment4PetService
   {
      public function Equipment4PetService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showHandBook() : void
      {
      }

      public function showEquipDetail(param1:int) : void
      {
      }

      public function showWareHouse() : void
      {
      }

      public function showGetWay(param1:int) : void
      {
      }

      public function getAllEquipment() : Vector.<Equipment4Pet>
      {
         return new Vector.<Equipment4Pet>();
      }

      public function getAllEquipmentArr() : Array
      {
         return [];
      }

      public function getAllEquipmentArrWithCallback(param1:Function) : void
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

      public function getAllInfo() : Object
      {
         return null;
      }

      public function addQualityByEquipment(param1:Equipment4Pet, param2:Sprite, param3:Number = 0, param4:int = 0, param5:int = 0, param6:int = 0) : void
      {
      }

      public function getPetEquipmentIcons(param1:String, param2:*, param3:Boolean = false, param4:int = 1, param5:Function = null, param6:int = 2, param7:int = 1) : Sprite
      {
         if(param5 != null)
         {
            try
            {
               param5();
            }
            catch(e:Error)
            {
            }
         }
         return null;
      }

      public function getPetDefEquipmentComs(param1:int) : Sprite
      {
         return null;
      }

      public function getIconByString(param1:String, param2:Boolean = true, param3:int = 0, param4:int = 0, param5:int = 0, param6:PetBriefInfo = null, param7:Boolean = false) : Vector.<Sprite>
      {
         return new Vector.<Sprite>();
      }

      public function getIconByEquipment(param1:Equipment4Pet, param2:Boolean = true, param3:int = 0, param4:int = 0, param5:int = 0, param6:PetBriefInfo = null, param7:Boolean = false) : Sprite
      {
         return null;
      }

      public function getIconByDefineId(param1:int, param2:int = 0, param3:int = 0, param4:int = 0, param5:int = 1) : Sprite
      {
         return null;
      }

      public function showEquipPanelWithPet(param1:int, param2:int) : void
      {
      }

      public function showLevelUpPanelWithPet(param1:int, param2:int) : void
      {
      }

      public function showReplacePanelWithPet(param1:int, param2:int) : void
      {
      }

      public function showValueUpPanelWithPet(param1:int, param2:int) : void
      {
      }

      public function showBreakThroughPanelWithPet(param1:int, param2:int) : void
      {
      }

      public function getEquipmentInfoByDefineId(param1:int) : EInfo
      {
         return null;
      }

      public function getEquipmentPropertyRateByDefineIdAndLevel(param1:int, param2:int) : Number
      {
         return 0;
      }

      public function getTopLevelByDefineId(param1:int) : int
      {
         return 0;
      }

      public function getPorpetyByPetInfo(param1:PetBriefInfo) : Array
      {
         return [];
      }

      public function getFormationTipsString(param1:FormationPetInfo) : String
      {
         return "";
      }

      public function getTotalEffectTipsString(param1:PetBriefInfo) : String
      {
         return "";
      }

      public function breakThrough(param1:Equipment4Pet, param2:Boolean, param3:Function = null) : void
      {
         if(param3 != null)
         {
            try
            {
               param3();
            }
            catch(e:Error)
            {
            }
         }
      }

      public function showBuyStonePanel(param1:Function) : void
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

      public function getBattlePropertyBySeq(param1:String, param2:int) : IBattlePropertySource
      {
         return null;
      }

      public function getBattlePowerBySeq(param1:String, param2:int) : int
      {
         return 0;
      }

      public function isStopLoadMovieClip() : Boolean
      {
         return false;
      }

      public function setStopLoadMovieClipState(param1:Boolean) : void
      {
      }
   }
}
