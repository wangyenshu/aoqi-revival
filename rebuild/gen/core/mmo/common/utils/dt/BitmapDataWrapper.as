// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt
{
   import flash.display.BitmapData;
   
   public class BitmapDataWrapper extends BitmapData
   {
      
      public static const EMPTY:BitmapDataWrapper = new BitmapDataWrapper(1,1);
      
      private var _x:Number;
      
      private var _y:Number;
      
      public function BitmapDataWrapper(param1:int, param2:int, param3:Boolean = true, param4:uint = 4294967295)
      {
         super(param1,param2,param3,param4);
      }
      
      public function get x() : Number
      {
         return this._x;
      }
      
      public function set x(param1:Number) : void
      {
         this._x = param1;
      }
      
      public function get y() : Number
      {
         return this._y;
      }
      
      public function set y(param1:Number) : void
      {
         this._y = param1;
      }
      
      override public function dispose() : void
      {
         if(this === EMPTY)
         {
            return;
         }
         super.dispose();
      }
   }
}

