// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.fb
{
   import flash.events.EventDispatcher;
   
   public class FbSceneMovieEventDispatcher extends EventDispatcher
   {
      
      private static var _instence:FbSceneMovieEventDispatcher = null;
      
      public function FbSceneMovieEventDispatcher()
      {
         super();
      }
      
      public static function get instence() : FbSceneMovieEventDispatcher
      {
         if(null == _instence)
         {
            _instence = new FbSceneMovieEventDispatcher();
         }
         return _instence;
      }
   }
}

