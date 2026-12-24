// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.text
{
   import flash.display.BitmapData;
   import flash.display.BitmapDataChannel;
   import flash.geom.ColorTransform;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class BitmapFont
   {
      
      private static var sHelperRect:Rectangle = new Rectangle();
      
      private static var sTransform:ColorTransform = new ColorTransform(0,0,0,1);
      
      private static var sHelperMat:Matrix = new Matrix();
      
      private static var sHelperBmd:BitmapData = new BitmapData(200,200,true,0);
      
      private static var sPoint0:Point = new Point(0,0);
      
      public var id:String;
      
      public var size:int;
      
      public var ttf:Boolean;
      
      public var resizable:Boolean;
      
      public var colored:Boolean;
      
      public var atlas:BitmapData;
      
      public var glyphs:Object;
      
      public function BitmapFont()
      {
         super();
         this.glyphs = {};
      }
      
      public function dispose() : void
      {
         if(this.atlas != null)
         {
            this.atlas.dispose();
         }
      }
      
      public function translateChannel(param1:int) : int
      {
         switch(param1)
         {
            case 1:
               return BitmapDataChannel.BLUE;
            case 2:
               return BitmapDataChannel.GREEN;
            case 4:
               return BitmapDataChannel.RED;
            case 8:
               return BitmapDataChannel.ALPHA;
            default:
               return 0;
         }
      }
      
      public function draw(param1:BitmapData, param2:BMGlyph, param3:Number, param4:Number, param5:uint, param6:Number) : void
      {
         param3 += Math.ceil(param2.offsetX * param6);
         param4 += Math.ceil(param2.offsetY * param6);
         var _loc7_:BitmapData = null;
         if(this.ttf)
         {
            if(this.atlas != null)
            {
               sHelperBmd.fillRect(sHelperBmd.rect,0);
               sHelperRect.x = 0;
               sHelperRect.y = 0;
               sHelperRect.width = param2.width;
               sHelperRect.height = param2.height;
               if(param2.channel == 0)
               {
                  sHelperBmd.fillRect(sHelperRect,0);
               }
               else
               {
                  sHelperBmd.fillRect(sHelperRect,4294967295);
               }
               sHelperRect.x = param2.x;
               sHelperRect.y = param2.y;
               if(param2.channel == 0)
               {
                  sHelperBmd.copyPixels(this.atlas,sHelperRect,sPoint0);
               }
               else
               {
                  sHelperBmd.copyChannel(this.atlas,sHelperRect,sPoint0,param2.channel,BitmapDataChannel.ALPHA);
               }
               _loc7_ = sHelperBmd;
            }
         }
         else if(param2.imageItem != null)
         {
            _loc7_ = param2.imageItem.image;
         }
         if(_loc7_ != null)
         {
            sHelperMat.identity();
            sHelperMat.scale(param6 * param2.width / _loc7_.width,param6 * param2.height / _loc7_.height);
            sHelperMat.translate(param3,param4);
            sHelperRect.x = param3;
            sHelperRect.y = param4;
            sHelperRect.width = Math.ceil(param2.width * param6);
            sHelperRect.height = Math.ceil(param2.height * param6);
            if(this.colored)
            {
               sTransform.redMultiplier = (param5 >> 16 & 0xFF) / 255;
               sTransform.greenMultiplier = (param5 >> 8 & 0xFF) / 255;
               sTransform.blueMultiplier = (param5 & 0xFF) / 255;
               param1.draw(_loc7_,sHelperMat,sTransform,null,sHelperRect,true);
            }
            else
            {
               param1.draw(_loc7_,sHelperMat,null,null,sHelperRect,true);
            }
         }
      }
   }
}

