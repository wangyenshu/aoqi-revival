// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.interact
{
   import flash.events.Event;
   
   public class InteractEvent extends Event
   {
      
      public static const INITED:String = "InteractInited";
      
      public static const ALL_INTERACT_INITED:String = "ALL_InteractInited";
      
      public static const All_FIRST_SCENE_EXT_INITED:String = "All_First_Scene_Ext_Inited";
      
      public static const COMMON_EVENT:String = "common_event";
      
      private var _params:Object;
      
      public function InteractEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

