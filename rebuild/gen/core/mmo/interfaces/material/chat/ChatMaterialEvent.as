// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.chat
{
   import flash.events.Event;
   
   public class ChatMaterialEvent extends Event
   {
      
      public static const INVENTORY_CHANGED:String = "chatMaterialInventoryChanged";
      
      public function ChatMaterialEvent()
      {
         super(INVENTORY_CHANGED);
      }
      
      override public function clone() : Event
      {
         return new ChatMaterialEvent();
      }
   }
}

