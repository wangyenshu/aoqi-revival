// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.clothes
{
   import flash.utils.Dictionary;
   import mmo.interfaces.avatar.SkinInfo;
   
   public class ClothesParts extends Dictionary
   {
      
      private var _clothesNo:String;
      
      private var _clothesPos:int;
      
      private var _skinInfo:SkinInfo;
      
      private var _sildeType:int;
      
      private var _standMovie:String = "";
      
      public function ClothesParts(param1:String, param2:int, param3:SkinInfo = null, param4:int = 0, param5:String = "")
      {
         super();
         this._clothesNo = param1;
         this._clothesPos = param2;
         this._skinInfo = param3;
         this._sildeType = param4;
         this._standMovie = param5;
      }
      
      public function get clothesNo() : String
      {
         return this._clothesNo;
      }
      
      public function get clothesPos() : int
      {
         return this._clothesPos;
      }
      
      public function get skinInfo() : SkinInfo
      {
         return this._skinInfo;
      }
      
      public function get sideType() : int
      {
         return this._sildeType;
      }
      
      public function get standMovie() : String
      {
         return this._standMovie;
      }
      
      private function __ref() : void
      {
         var _loc1_:ClothesSideTypes = null;
      }
   }
}

