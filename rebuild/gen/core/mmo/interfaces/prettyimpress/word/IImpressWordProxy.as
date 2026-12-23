// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.prettyimpress.word
{
   import flash.display.Sprite;
   import flash.geom.Point;
   import mmo.interfaces.IDispose;
   
   public interface IImpressWordProxy extends IDispose
   {
      
      function setImpressWordInfo(param1:String, param2:ImpressWordStyleInfo) : void;
      
      function getWordSprite() : Sprite;
      
      function getWordTextFieldList() : Array;
      
      function nextDisplayPerFrame() : void;
      
      function getValidSize() : Point;
   }
}

