// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.zoo.event
{
   import flash.events.Event;
   
   public class ZooEvent extends Event
   {
      
      public static const OPEN_ZOO_STORE_PANEL:String = "openZooStorePanel";
      
      public static const CLOSE_ZOO_STORE_PANEL:String = "closeZooStorePanel";
      
      public static const DEL_ZOO_STORE_ITEM:String = "delZooStoreItem";
      
      public static const USE_ITEM_COUNT:String = "useItemCount";
      
      public static const USE_FODDER_COUNT:String = "useFodderCount";
      
      public static const ZOOINFO_INIT_COMPLETE:String = "zooInfoInitComplete";
      
      public static const ZOO_LEVEL_UPDATE_COMPLETE:String = "zooLevelUpdateComplete";
      
      public static const ZOO_EXPAND_COMPLETE:String = "zooExpandComplete";
      
      public static const ZOO_FRESH_COMPLETE:String = "zooFreshComplete";
      
      public static const ZOO_GET_EXPERIENCE:String = "zooGetExperience";
      
      private var _params:Object;
      
      public function ZooEvent(param1:String, param2:Object)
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

