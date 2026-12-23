// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.map
{
   import flash.events.Event;
   
   public class MapServiceEvent extends Event
   {
      
      public static const CLICKED_DREAM_ISLAND_SHADOW:String = "clicked_dream_island_shadow";
      
      public static const ON_HOW_TO_FIND:String = "on_how_to_find";
      
      public static const ON_PET_SEARCH_CLICK:String = "on_pet_search_click";
      
      public static const ON_SCENE_SEARCH_CLICK:String = "on_scene_search_click";
      
      private var _params:Object;
      
      public function MapServiceEvent(param1:String, param2:Object = null)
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

