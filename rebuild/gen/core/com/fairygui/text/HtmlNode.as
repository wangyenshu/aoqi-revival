// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.text
{
   import flash.display.DisplayObject;
   
   public class HtmlNode
   {
      
      public var charStart:int;
      
      public var charEnd:int;
      
      public var element:HtmlElement;
      
      public var displayObject:DisplayObject;
      
      public var topY:Number;
      
      public function HtmlNode()
      {
         super();
      }
      
      public function reset() : void
      {
         this.charStart = -1;
         this.charEnd = -1;
         this.displayObject = null;
      }
   }
}

