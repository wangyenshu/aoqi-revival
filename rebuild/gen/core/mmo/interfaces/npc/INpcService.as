// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.npc
{
   import flash.display.DisplayObject;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.IInitService;
   
   public interface INpcService extends IInitService
   {
      
      function initNpc() : void;
      
      function showNpcPanel(param1:int, param2:String, param3:String) : void;
      
      function showNpcPanelByKey(param1:String) : void;
      
      function showNpcPanelFreelyByXml(param1:XML, param2:int, param3:int = 1, param4:Boolean = false, param5:int = 0, param6:Boolean = false) : void;
      
      function removeNpcFromScene(param1:int) : void;
      
      function showNpc(param1:int) : void;
      
      function addNpcToScene(param1:int, param2:int = -1, param3:Number = Infinity, param4:Number = Infinity, param5:int = 0, param6:int = 0) : void;
      
      function getNpcView(param1:int) : DisplayObject;
      
      function changeNpcView(param1:int, param2:int, param3:Point = null) : void;
      
      function addNpcInteraction(param1:int, param2:String, param3:String, param4:int = 1, param5:Boolean = true) : void;
      
      function removeNpcInteraction(param1:int, param2:String) : void;
      
      function addTaskTalk(param1:String, param2:XML) : void;
      
      function getNpcNameById(param1:int) : String;
      
      function getNpcSprite(param1:int) : DisplayObject;
      
      function loadNpcIcon(param1:int, param2:int, param3:ApplicationDomain, param4:Function, param5:*) : void;
      
      function getNpcGenerateInfo(param1:int) : NpcGenerateInfo;
      
      function loadNpcSceneView(param1:int, param2:int, param3:ApplicationDomain, param4:Function, param5:*) : void;
      
      function getAllNpcGenerateInfoByScene(param1:String) : Array;
   }
}

