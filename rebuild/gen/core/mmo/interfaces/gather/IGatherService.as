// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.gather
{
   import flash.display.DisplayObject;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.material.Material;
   
   public interface IGatherService extends IInitService
   {
      
      function get isCollecting() : Boolean;
      
      function getPointInfoById(param1:int) : GatherPointInfo;
      
      function getAllPointInfo() : Vector.<GatherPointInfo>;
      
      function addGatherPoint(param1:GatherPointInfo) : void;
      
      function registerGatherMaterial(param1:int, param2:DisplayObject, param3:Material) : void;
      
      function registerFakeGatherMaterial(param1:DisplayObject, param2:String, param3:Function) : void;
   }
}

