// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.wealthmanager
{
   import flash.events.EventDispatcher;
   
   public class WealthManagerEventDispatcher extends EventDispatcher
   {
      
      private static var alchemyDispatcher:WealthManagerEventDispatcher;
      
      public function WealthManagerEventDispatcher()
      {
         super();
      }
      
      public static function getInstance() : WealthManagerEventDispatcher
      {
         if(alchemyDispatcher == null)
         {
            alchemyDispatcher = new WealthManagerEventDispatcher();
         }
         return alchemyDispatcher;
      }
   }
}

