// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familytalk
{
   import flash.events.EventDispatcher;
   
   public class FamilyTalkEventDispatcher extends EventDispatcher
   {
      
      private static var dispatcher:FamilyTalkEventDispatcher;
      
      public function FamilyTalkEventDispatcher()
      {
         super();
      }
      
      public static function getInstance() : FamilyTalkEventDispatcher
      {
         if(dispatcher == null)
         {
            dispatcher = new FamilyTalkEventDispatcher();
         }
         return dispatcher;
      }
   }
}

