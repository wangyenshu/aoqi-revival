// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   public class MaterialQuality
   {
      
      private static var _qualityByCode:Object = {};
      
      public static const D:MaterialQuality = new MaterialQuality(1,"D",5622886,1);
      
      public static const C:MaterialQuality = new MaterialQuality(2,"C",5086975,2);
      
      public static const B:MaterialQuality = new MaterialQuality(3,"B",11955711,3);
      
      public static const A:MaterialQuality = new MaterialQuality(4,"A",16750848,4);
      
      public static const S:MaterialQuality = new MaterialQuality(5,"S",16731471,5);
      
      public static const TRANSPARENT:MaterialQuality = new MaterialQuality(6,"",16777215,0);
      
      public static const GRAY_RESERVED:MaterialQuality = new MaterialQuality(7,"",8421504,0);
      
      private var _frame:int;
      
      private var _code:String;
      
      private var _color:uint;
      
      private var _qualityOrder:int;
      
      public function MaterialQuality(param1:int, param2:String, param3:uint, param4:int)
      {
         super();
         this._frame = param1;
         this._code = param2;
         this._color = param3;
         this._qualityOrder = param4;
         if(param2 != null && param2 != "")
         {
            _qualityByCode[param2] = this;
         }
      }
      
      public static function getByCode(param1:String) : MaterialQuality
      {
         if(param1 == null)
         {
            return getLowestQuality();
         }
         var _loc2_:MaterialQuality = _qualityByCode[param1.toUpperCase()] as MaterialQuality;
         return _loc2_ == null ? getLowestQuality() : _loc2_;
      }
      
      public static function getLowestQuality() : MaterialQuality
      {
         return D;
      }
      
      public static function getTransparentQuality() : MaterialQuality
      {
         return TRANSPARENT;
      }
      
      public function get frame() : int
      {
         return this._frame;
      }
      
      public function get code() : String
      {
         return this._code;
      }
      
      public function get color() : uint
      {
         return this._color;
      }
      
      public function compareTo(param1:MaterialQuality) : int
      {
         return this._qualityOrder - param1._qualityOrder;
      }
   }
}

