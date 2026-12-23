// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.icon
{
   import flash.display.InteractiveObject;
   import mmo.interfaces.IService;
   
   public interface IIconService extends IService
   {
      
      function insert(param1:String, param2:InteractiveObject, param3:int, param4:String, param5:int = 0, param6:int = -1) : void;
      
      function getIconByKey(param1:String) : InteractiveObject;
      
      function remove(param1:String) : Boolean;
      
      function refreash() : void;
      
      function clearAllIcon() : void;
      
      function resetTips(param1:String, param2:String) : void;
   }
}

