// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.stargod
{
   import mmo.interfaces.material.Material;
   
   public class StarGodItem extends Material
   {
      
      public static const QUALITY_FRAGMENT:int = 0;
      
      public static const QUALITY_XING_YUAN:int = 1;
      
      public static const QUALITY_STAR_GOD_GREEN:int = 2;
      
      public static const QUALITY_STAR_GOD_BLUE:int = 3;
      
      public static const QUALITY_STAR_GOD_PURPLE:int = 4;
      
      public static const QUALITY_STAR_GOD_GOLD:int = 5;
      
      public static const QUALITY_STAR_GOD_RED:int = 6;
      
      private var _starGodType:int;
      
      private var _quality:int;
      
      private var _limited:Boolean;
      
      public function StarGodItem(param1:int, param2:int, param3:String, param4:int, param5:int, param6:Boolean, param7:int, param8:Boolean, param9:int, param10:String, param11:int, param12:int, param13:Boolean, param14:String = "")
      {
         super(param1,param2,param3,param4,param5,param6,param7,param8,param9,param10,param14);
         this._starGodType = param11;
         this._quality = param12;
         this._limited = param13;
      }
      
      public function get starGodType() : int
      {
         return this._starGodType;
      }
      
      public function get quality() : int
      {
         return this._quality;
      }
      
      public function get changeable() : Boolean
      {
         return this._starGodType == 24 || this._starGodType == 25;
      }
      
      public function get limited() : Boolean
      {
         return this._limited;
      }
      
      public function get info() : String
      {
         return this.description;
      }
   }
}

