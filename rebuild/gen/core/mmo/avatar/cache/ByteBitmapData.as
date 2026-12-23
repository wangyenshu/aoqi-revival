// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.cache
{
   import flash.display.BitmapData;
   import flash.geom.Rectangle;
   import flash.utils.ByteArray;
   
   public class ByteBitmapData
   {
      
      private var _bytes:ByteArray;
      
      private var _rect:Rectangle;
      
      private var _bitmapData:BitmapData;
      
      public function ByteBitmapData(param1:BitmapData)
      {
         var bitmapData:BitmapData = param1;
         super();
         if(bitmapData != null)
         {
            try
            {
               this._bitmapData = bitmapData.clone();
            }
            catch(er:Error)
            {
            }
         }
      }
      
      public function get bitmapData() : BitmapData
      {
         if(this._bytes == null)
         {
            return this._bitmapData;
         }
         this._bytes.uncompress();
         this._bitmapData = new BitmapData(this._rect.width,this._rect.height,true,0);
         this._bitmapData.setVector(this._rect,this._bytes.readObject());
         this._bytes.clear();
         this._bytes = null;
         return this._bitmapData;
      }
      
      public function getCacheMemory() : Number
      {
         if(this._bytes != null)
         {
            return this._bytes.length;
         }
         if(this._bitmapData == null)
         {
            return 0;
         }
         return this._bitmapData.width * this._bitmapData.height * 4;
      }
      
      public function dispose() : void
      {
         if(this._bitmapData != null)
         {
            this._bitmapData.dispose();
         }
         this._bitmapData = null;
         this._bytes = null;
         this._rect = null;
      }
   }
}

