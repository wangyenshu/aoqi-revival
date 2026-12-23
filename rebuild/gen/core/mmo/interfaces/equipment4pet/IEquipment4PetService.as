// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.equipment4pet
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.formation.FormationPetInfo;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface IEquipment4PetService extends IInitService
   {
      
      function showHandBook() : void;
      
      function showEquipDetail(param1:int) : void;
      
      function showWareHouse() : void;
      
      function showGetWay(param1:int) : void;
      
      function getAllEquipment() : Vector.<Equipment4Pet>;
      
      function getAllEquipmentArr() : Array;
      
      function getAllEquipmentArrWithCallback(param1:Function) : void;
      
      function getAllInfo() : Object;
      
      function addQualityByEquipment(param1:Equipment4Pet, param2:Sprite, param3:Number = 0, param4:int = 0, param5:int = 0, param6:int = 0) : void;
      
      function getPetEquipmentIcons(param1:String, param2:*, param3:Boolean = false, param4:int = 1, param5:Function = null, param6:int = 2, param7:int = 1) : Sprite;
      
      function getPetDefEquipmentComs(param1:int) : Sprite;
      
      function getIconByString(param1:String, param2:Boolean = true, param3:int = 0, param4:int = 0, param5:int = 0, param6:PetBriefInfo = null, param7:Boolean = false) : Vector.<Sprite>;
      
      function getIconByEquipment(param1:Equipment4Pet, param2:Boolean = true, param3:int = 0, param4:int = 0, param5:int = 0, param6:PetBriefInfo = null, param7:Boolean = false) : Sprite;
      
      function getIconByDefineId(param1:int, param2:int = 0, param3:int = 0, param4:int = 0, param5:int = 1) : Sprite;
      
      function showEquipPanelWithPet(param1:int, param2:int) : void;
      
      function showLevelUpPanelWithPet(param1:int, param2:int) : void;
      
      function showReplacePanelWithPet(param1:int, param2:int) : void;
      
      function showValueUpPanelWithPet(param1:int, param2:int) : void;
      
      function showBreakThroughPanelWithPet(param1:int, param2:int) : void;
      
      function getEquipmentInfoByDefineId(param1:int) : EInfo;
      
      function getEquipmentPropertyRateByDefineIdAndLevel(param1:int, param2:int) : Number;
      
      function getTopLevelByDefineId(param1:int) : int;
      
      function getPorpetyByPetInfo(param1:PetBriefInfo) : Array;
      
      function getFormationTipsString(param1:FormationPetInfo) : String;
      
      function getTotalEffectTipsString(param1:PetBriefInfo) : String;
      
      function breakThrough(param1:Equipment4Pet, param2:Boolean, param3:Function = null) : void;
      
      function showBuyStonePanel(param1:Function) : void;
      
      function getBattlePropertyBySeq(param1:String, param2:int) : IBattlePropertySource;
      
      function getBattlePowerBySeq(param1:String, param2:int) : int;
      
      function isStopLoadMovieClip() : Boolean;
      
      function setStopLoadMovieClipState(param1:Boolean) : void;
   }
}

