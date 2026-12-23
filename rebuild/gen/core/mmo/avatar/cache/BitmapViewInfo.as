// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.cache
{
   import flash.display.Bitmap;
   
   public class BitmapViewInfo
   {
      
      public var row:int;
      
      public var col:int;
      
      public var bitmap:Bitmap;
      
      public function BitmapViewInfo(param1:int, param2:int, param3:Bitmap)
      {
         super();
         this.row = param1;
         this.col = param2;
         this.bitmap = param3;
      }
      
      public function dispose() : void
      {
         if(this.bitmap != null && this.bitmap.bitmapData != null)
         {
            this.bitmap.bitmapData.dispose();
            this.bitmap.bitmapData = null;
         }
         this.bitmap = null;
      }
   }
}

