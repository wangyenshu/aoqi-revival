// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.config
{
   public class TipsTxtUnitInfo
   {
      
      private var _content:String;
      
      private var _fillColor:String;
      
      private var _size:int;
      
      public function TipsTxtUnitInfo(param1:String, param2:String, param3:int)
      {
         super();
         this._content = param1;
         this._fillColor = param2;
         this._size = param3;
      }
      
      public function get size() : int
      {
         return this._size;
      }
      
      public function get fillColor() : String
      {
         return this._fillColor;
      }
      
      public function get content() : String
      {
         return this._content;
      }
   }
}

