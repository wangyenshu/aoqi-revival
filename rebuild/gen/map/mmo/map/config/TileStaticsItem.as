// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.config
{
   public class TileStaticsItem
   {
      
      private var _key:String;
      
      private var _statId:Array;
      
      private var _desc:String;
      
      public function TileStaticsItem(param1:String, param2:Array, param3:String)
      {
         super();
         this._key = param1;
         this._statId = param2;
         this._desc = param3;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get statIds() : Array
      {
         return this._statId;
      }
      
      public function get key() : String
      {
         return this._key;
      }
   }
}

