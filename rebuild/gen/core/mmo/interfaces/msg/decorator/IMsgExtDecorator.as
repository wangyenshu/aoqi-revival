// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.msg.decorator
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   
   public interface IMsgExtDecorator extends IMsgDecorator
   {
      
      function decorateIcon(param1:DisplayObject) : Sprite;
      
      function decorateList(param1:Sprite) : Sprite;
      
      function decorateMsg(param1:Array) : Array;
   }
}

