// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.cache
{
   import flash.display.BitmapData;
   import flash.geom.Rectangle;
   
   public class FrameData
   {
      
      private static var currentIndex:int = 0;
      
      private var _byteBitmapData:ByteBitmapData;
      
      private var _scaleX:Number = 1;
      
      private var _rect:Rectangle;
      
      private var _index:*;
      
      private var roateFrameData:FrameData;
      
      public function FrameData(param1:ByteBitmapData, param2:Rectangle)
      {
         super();
         this._byteBitmapData = param1;
         this._rect = param2;
         this._index = currentIndex;
         ++currentIndex;
      }
      
      public function get scaleX() : Number
      {
         return this._scaleX;
      }
      
      public function get rect() : Rectangle
      {
         return this._rect;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function get bitmapData() : BitmapData
      {
         if(this._byteBitmapData == null)
         {
            return null;
         }
         return this._byteBitmapData.bitmapData;
      }
      
      public function getRoateData() : FrameData
      {
         if(this.roateFrameData != null)
         {
            return this.roateFrameData;
         }
         if(this.bitmapData == null)
         {
            return this;
         }
         var _loc1_:Rectangle = new Rectangle(-this._rect.x,this._rect.y,this._rect.width,this._rect.height);
         this.roateFrameData = new FrameData(this._byteBitmapData,_loc1_);
         this.roateFrameData._scaleX = -1;
         return this.roateFrameData;
      }
      
      public function getCacheMemory() : Number
      {
         if(this._byteBitmapData == null)
         {
            return 0;
         }
         return this._byteBitmapData.getCacheMemory();
      }
      
      public function dispose() : void
      {
         if(this.roateFrameData != null)
         {
            this.roateFrameData._byteBitmapData = null;
            this.roateFrameData = null;
         }
         if(this._byteBitmapData != null)
         {
            this._byteBitmapData.dispose();
         }
         this._byteBitmapData = null;
      }
   }
}

