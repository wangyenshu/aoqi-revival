// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class Margin
   {
      
      public var left:int;
      
      public var right:int;
      
      public var top:int;
      
      public var bottom:int;
      
      public function Margin()
      {
         super();
      }
      
      public function parse(param1:String) : void
      {
         var _loc3_:int = 0;
         var _loc2_:Array = param1.split(",");
         if(_loc2_.length == 1)
         {
            _loc3_ = int(_loc2_[0]);
            this.top = _loc3_;
            this.bottom = _loc3_;
            this.left = _loc3_;
            this.right = _loc3_;
         }
         else
         {
            this.top = int(_loc2_[0]);
            this.bottom = int(_loc2_[1]);
            this.left = int(_loc2_[2]);
            this.right = int(_loc2_[3]);
         }
      }
      
      public function copy(param1:Margin) : void
      {
         this.top = param1.top;
         this.bottom = param1.bottom;
         this.left = param1.left;
         this.right = param1.right;
      }
   }
}

