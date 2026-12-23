// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.chat
{
   import flash.events.Event;
   
   public class ChatServiceEvent extends Event
   {
      
      public static const OnSwitchTab:String = "OnSwitchTab";
      
      public static const OnGetNewMsg:String = "OnGetNewMsg";
      
      private var _params:Object;
      
      public function ChatServiceEvent(param1:String, param2:Object = null)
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

