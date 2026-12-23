// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.newbie
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class NewbieEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:NewbieEventDispatcher;
      
      public function NewbieEventDispatcher()
      {
         super(null);
      }
      
      public static function getInstance() : NewbieEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new NewbieEventDispatcher();
         }
         return _instance;
      }
      
      override public function dispatchEvent(param1:Event) : Boolean
      {
         return super.dispatchEvent(param1);
      }
   }
}

