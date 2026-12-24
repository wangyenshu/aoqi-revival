// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.tween
{
   public class TweenValue
   {
      
      public var x:Number;
      
      public var y:Number;
      
      public var z:Number;
      
      public var w:Number;
      
      public function TweenValue()
      {
         super();
         this.x = this.y = this.z = this.w = 0;
      }
      
      public function get color() : uint
      {
         return (uint(this.w) << 24) + (uint(this.x) << 16) + (uint(this.y) << 8) + uint(this.z);
      }
      
      public function set color(param1:uint) : void
      {
         this.x = (param1 & 0xFF0000) >> 16;
         this.y = (param1 & 0xFF00) >> 8;
         this.z = param1 & 0xFF;
         this.w = (param1 & 0xFF000000) >> 24;
      }
      
      public function getField(param1:int) : Number
      {
         switch(param1)
         {
            case 0:
               return this.x;
            case 1:
               return this.y;
            case 2:
               return this.z;
            case 3:
               return this.w;
            default:
               throw new Error("Index out of bounds: " + param1);
         }
      }
      
      public function setField(param1:int, param2:Number) : void
      {
         switch(param1)
         {
            case 0:
               this.x = param2;
               break;
            case 1:
               this.y = param2;
               break;
            case 2:
               this.z = param2;
               break;
            case 3:
               this.w = param2;
               break;
            default:
               throw new Error("Index out of bounds: " + param1);
         }
      }
      
      public function setZero() : void
      {
         this.x = this.y = this.z = this.w = 0;
      }
   }
}

