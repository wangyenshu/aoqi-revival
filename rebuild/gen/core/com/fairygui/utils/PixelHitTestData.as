// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.utils
{
   import flash.utils.ByteArray;
   
   public class PixelHitTestData
   {
      
      public var pixelWidth:int;
      
      public var scale:Number;
      
      public var pixels:Vector.<int>;
      
      public function PixelHitTestData()
      {
         super();
      }
      
      public function load(param1:ByteArray) : void
      {
         var _loc4_:int = 0;
         param1.readInt();
         this.pixelWidth = param1.readInt();
         this.scale = param1.readByte();
         var _loc2_:int = param1.readInt();
         this.pixels = new Vector.<int>(_loc2_);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.readByte();
            if(_loc4_ < 0)
            {
               _loc4_ += 256;
            }
            this.pixels[_loc3_] = _loc4_;
            _loc3_++;
         }
      }
   }
}

