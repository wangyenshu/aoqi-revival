// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.text
{
   import flash.display.DisplayObject;
   
   public interface IRichTextObjectFactory
   {
      
      function createObject(param1:String, param2:int, param3:int) : DisplayObject;
      
      function freeObject(param1:DisplayObject) : void;
   }
}

