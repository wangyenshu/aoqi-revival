// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.itempush
{
   import mmo.interfaces.IInitService;
   
   public interface IItemPushService extends IInitService
   {
      
      function push(param1:int, param2:int, param3:int, param4:Function = null) : Boolean;
      
      function pushList(param1:Array, param2:Function = null) : Boolean;
      
      function hasApproach(param1:int, param2:int) : Boolean;
      
      function showApproachList(param1:int, param2:int) : Boolean;
      
      function checkMaterialsAndPush(param1:*, param2:Function = null, param3:Function = null, param4:Function = null) : void;
   }
}

