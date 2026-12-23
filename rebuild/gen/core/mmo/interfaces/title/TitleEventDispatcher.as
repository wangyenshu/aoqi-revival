// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.title
{
   import flash.events.EventDispatcher;
   
   public class TitleEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:TitleEventDispatcher;
      
      public function TitleEventDispatcher()
      {
         super(null);
      }
      
      public static function getInstance() : TitleEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new TitleEventDispatcher();
         }
         return _instance;
      }
   }
}

