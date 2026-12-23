// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petpark
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.IInitService;
   
   public interface IPetParkService extends IInitService
   {
      
      function enterPetPark(param1:String = null, param2:Boolean = false) : void;
      
      function enterPetParkWithNews(param1:String = null) : void;
      
      function getEventDispatcher() : EventDispatcher;
      
      function getFossilEggView(param1:Boolean = false, param2:Number = 0, param3:Number = 0) : Sprite;
      
      function openHandBookPanel(param1:int = -1) : void;
      
      function openGuidePanel() : void;
      
      function getAncientPetRaceId(param1:int = -1) : Array;
      
      function getPetLvUpNeedExp(param1:int, param2:int = 0) : int;
      
      function getPetLvUpFossil(param1:int, param2:int = 0) : int;
      
      function getPetLvUpDiamond(param1:int, param2:int = 0) : int;
      
      function getPetLvUpGoldcoin(param1:int, param2:int = 0) : int;
   }
}

