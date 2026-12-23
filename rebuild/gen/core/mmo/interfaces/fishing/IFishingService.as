// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.fishing
{
   import mmo.interfaces.IService;
   
   public interface IFishingService extends IService
   {
      
      function goFishingByTime(param1:int, param2:Function = null, param3:Array = null, param4:* = null) : void;
      
      function get isFishing() : Boolean;
      
      function showHowToFish() : void;
      
      function getLevelByExp(param1:int) : Object;
   }
}

