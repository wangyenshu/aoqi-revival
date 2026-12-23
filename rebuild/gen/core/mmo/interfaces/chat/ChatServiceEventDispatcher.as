// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.chat
{
   import flash.events.EventDispatcher;
   
   public class ChatServiceEventDispatcher extends EventDispatcher
   {
      
      private static var dispatcher:ChatServiceEventDispatcher;
      
      public function ChatServiceEventDispatcher()
      {
         super();
      }
      
      public static function getInstance() : ChatServiceEventDispatcher
      {
         if(dispatcher == null)
         {
            dispatcher = new ChatServiceEventDispatcher();
         }
         return dispatcher;
      }
   }
}

