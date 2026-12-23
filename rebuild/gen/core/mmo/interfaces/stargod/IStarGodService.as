// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.stargod
{
   import com.fairygui.GComponent;
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetStarGod;
   
   public interface IStarGodService extends IInitService
   {
      
      function showStarGodPanel(param1:Function = null) : void;
      
      function showStarGodPackage(param1:int = -1, param2:Function = null) : void;
      
      function showOperationPanel(param1:int, param2:int, param3:int, param4:Function = null) : void;
      
      function getStarGodPowerTips(param1:int, param2:String) : Sprite;
      
      function getStarGodPowerTipsString(param1:int, param2:String) : String;
      
      function getPetStarGodIcons(param1:String, param2:* = undefined, param3:int = 3, param4:Boolean = false, param5:int = 0, param6:Function = null, param7:Array = null) : Sprite;
      
      function getPetStarGodIconsX(param1:PetBriefInfo, param2:int = 3, param3:Boolean = false, param4:Function = null) : Sprite;
      
      function getStarGod(param1:String, param2:int = 0, param3:Boolean = true, param4:* = undefined, param5:Boolean = true) : Sprite;
      
      function getStarGodG(param1:String, param2:int = 0, param3:Boolean = true, param4:* = undefined) : GComponent;
      
      function getStargodById(param1:int, param2:int = 0, param3:Boolean = true) : Sprite;
      
      function getStargodByIdG(param1:int, param2:int = 0, param3:Boolean = true) : GComponent;
      
      function getPropertyByDefineId(param1:int) : int;
      
      function getStarGodState(param1:String) : Array;
      
      function getStarGodStateX(param1:String) : Array;
      
      function getRecommendStargodByRaceId(param1:int) : Sprite;
      
      function getRecommendStargodByStarIds(param1:Array) : Sprite;
      
      function checkCanEquipStargodOnPet(param1:int, param2:int) : int;
      
      function selectChangeableMapping(param1:PetBriefInfo, param2:int) : void;
      
      function setBlockControlUnit(param1:*) : Function;
      
      function showStarGodBookPanel() : void;
      
      function getBattlePower(param1:PetStarGod) : int;
      
      function getBattleProperty(param1:PetStarGod) : IBattlePropertySource;
      
      function showStarGod100Panel() : void;
      
      function showPubliciPanel() : void;
      
      function showXingYunIntroduce() : void;
      
      function showXingYunExchange() : void;
      
      function showExchangePanel() : void;
      
      function showCommendPanel(param1:int) : void;
      
      function showCompoundPanel() : void;
      
      function initStoneData(param1:Function) : void;
      
      function finishStoneActivity(param1:int) : void;
      
      function getLevelMaxExp(param1:int) : int;
      
      function isStopLoadMovieClip() : Boolean;
      
      function setStopLoadMovieClipState(param1:Boolean) : void;
   }
}

