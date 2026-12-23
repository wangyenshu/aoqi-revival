// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.redpoint
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.events.EventDispatcher;
   import flash.utils.describeType;
   import flash.utils.getDefinitionByName;
   import mmo.common.helper.ActUtil;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.utils.dt.ClientXT;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.loader.Loader;
   import mmo.loader.common.datastructures.HashMap;

   public class RedPointManager extends EventDispatcher
   {
      private static var __revival_one:RedPointManager;
      public function RedPointManager()
      {
         super();
      }
      public static function get instance() : RedPointManager
      {
         if(__revival_one == null)
         {
            __revival_one = new RedPointManager();
         }
         return __revival_one;
      }
      public static function setRedPoint(param1:GComponent, param2:String, param3:Number = 0, param4:Number = 0) : void
      {
         
      }
      public static function clear(param1:GComponent, param2:String) : void
      {
         
      }
      public function init(param1:Function) : void
      {
         
      }
      public function updateRedState(param1:*, param2:Boolean) : void
      {
         
      }
      public function getRedState(param1:*) : Boolean
      {
         return false;
      }
   }
}
