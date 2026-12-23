// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.homeland.map
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   
   public class HomeLandShotcutRequest
   {
      
      private var _rect:Rectangle;
      
      private var _callback:Function;
      
      private var _background:Sprite;
      
      private var _bitmapData:BitmapData = null;
      
      public function HomeLandShotcutRequest(param1:Number, param2:Number, param3:Number, param4:Number, param5:Function, param6:Sprite = null)
      {
         super();
         this._rect = new Rectangle(param1,param2,param3,param4);
         this._callback = param5;
         this._background = param6;
      }
      
      public function drawBegin() : void
      {
         this._bitmapData = new BitmapData(this._rect.width,this._rect.height,true,0);
      }
      
      public function draw(param1:DisplayObject) : void
      {
         this._bitmapData.draw(param1,new Matrix(1,0,0,1,param1.x - this._rect.x,param1.y - this._rect.y));
      }
      
      public function callback() : void
      {
         this._callback(new Bitmap(this._bitmapData));
      }
   }
}

