// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.vip
{
   import flash.events.Event;
   
   public class VipEvent extends Event
   {
      
      public static const RSPN_VIEW_OTHER_VIP_INFO:String = "cmd_view_other_vip_info";
      
      public static const SHOW_NONVIP2VIP:String = "show_nonvip2vip";
      
      private var _params:Object;
      
      public function VipEvent(param1:String, param2:Object = null)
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

