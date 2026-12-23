// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.prettyimpress.word
{
   public class ImpressWordStyleInfo
   {
      
      private var _wordStyleType:int;
      
      private var _font:String;
      
      private var _arrColorUintList:Array = [];
      
      private var _rollColorDelay:Number;
      
      private var _rollDirect:int;
      
      private var _filters:Array;
      
      public function ImpressWordStyleInfo(param1:int, param2:String, param3:Array, param4:Number = 0, param5:int = 0, param6:Array = null)
      {
         super();
         this._wordStyleType = param1;
         this._font = param2;
         this._arrColorUintList = param3;
         this._rollColorDelay = param4;
         this._rollDirect = param5;
         this._filters = param6 == null ? [] : param6.concat();
      }
      
      public function clone() : ImpressWordStyleInfo
      {
         return new ImpressWordStyleInfo(this._wordStyleType,this._font,this._arrColorUintList,this._rollColorDelay,this._rollDirect,this._filters);
      }
      
      public function get wordStyleType() : int
      {
         return this._wordStyleType;
      }
      
      public function get font() : String
      {
         return this._font;
      }
      
      public function get arrColorUintList() : Array
      {
         return this._arrColorUintList;
      }
      
      public function get rollColorDelay() : Number
      {
         return this._rollColorDelay;
      }
      
      public function get rollDirect() : int
      {
         return this._rollDirect;
      }
      
      public function get filters() : Array
      {
         return this._filters.concat();
      }
   }
}

