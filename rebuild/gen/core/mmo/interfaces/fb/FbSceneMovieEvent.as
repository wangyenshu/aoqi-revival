// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.fb
{
   import flash.events.Event;
   
   public class FbSceneMovieEvent extends Event
   {
      
      public static const FB_SCENE_MOVIE_EVENT_BEGIN:String = "fb_scene_movie_event_begin";
      
      public static const FB_SCENE_MOVIE_EVENT_END:String = "fb_scene_movie_event_end";
      
      public static const FB_SCENE_MOVIE_PLAYER_INITED:String = "fb_scene_movie_player_inited";
      
      private var _param:Object;
      
      public function FbSceneMovieEvent(param1:String, param2:Object)
      {
         super(param1);
         this._param = param2;
      }
      
      public function get pars() : Object
      {
         return this._param;
      }
   }
}

