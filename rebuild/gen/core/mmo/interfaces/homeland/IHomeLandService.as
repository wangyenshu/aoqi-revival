// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.homeland
{
   import flash.events.IEventDispatcher;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.homeland.map.HomeLandDecorate;
   import mmo.interfaces.homeland.map.HomeLandDecorateDefine;
   import mmo.interfaces.homeland.map.HomeLandFacilityDefine;
   import mmo.interfaces.homeland.map.HomeLandMapObjectDefine;
   import mmo.interfaces.homeland.map.HomeLandShotcutRequest;
   
   public interface IHomeLandService extends IEventDispatcher, IInitService
   {
      
      function showHomelandPanel() : void;
      
      function get hasJoinedHomeland() : Boolean;
      
      function showCreateHomeland() : void;
      
      function showJoinHomeland(param1:int = 0) : void;
      
      function showHomelandHud(param1:int = 0) : void;
      
      function showHomelandInfo(param1:int) : void;
      
      function showBuySingleHlmPanel(param1:Function = null) : void;
      
      function inviteToJoinHomeland(param1:String) : void;
      
      function getHomelandSimpleInfoByHomelandId(param1:int, param2:Function) : void;
      
      function applyJoinHomeland(param1:int, param2:String) : void;
      
      function queryHomelandInfoByNickname(param1:String, param2:Function) : void;
      
      function showBuyMapObjectPanel(param1:HomeLandMapObjectDefine, param2:Boolean = false, param3:Function = null) : *;
      
      function addPersonalPropersity(param1:int) : void;
      
      function addWeeklyHomeLandHlm(param1:int) : void;
      
      function addHomelandProsperity(param1:int) : void;
      
      function sendMsg(param1:String) : void;
      
      function sendSmile(param1:int) : void;
      
      function getMessageRecord() : Array;
      
      function get homelandInfo() : IHomelandInfo;
      
      function enterMyHomeLand() : void;
      
      function enterOtherHomeLand(param1:int) : void;
      
      function enterDesignMode() : void;
      
      function getMyDecorates() : Vector.<HomeLandDecorate>;
      
      function getMyDecoratesInCallback(param1:Function) : void;
      
      function getDecorateDefine(param1:int, param2:int) : HomeLandDecorateDefine;
      
      function getFacilityDefine(param1:int) : HomeLandFacilityDefine;
      
      function shotcutGarden(param1:Object, param2:HomeLandShotcutRequest) : void;
      
      function shotcutHomeLand(param1:Object, param2:HomeLandShotcutRequest, param3:Array = null) : void;
   }
}

