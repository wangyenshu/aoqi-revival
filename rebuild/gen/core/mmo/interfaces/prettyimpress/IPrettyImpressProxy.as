// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.prettyimpress
{
   import flash.display.Sprite;
   import flash.geom.Point;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.prettyimpress.word.ImpressWordStyleInfo;
   
   public interface IPrettyImpressProxy extends IDispose
   {
      
      function setImpressInfo(param1:PrettyImpressInfo) : void;
      
      function getImpressSprite() : Sprite;
      
      function getBoardLayerSprite() : Sprite;
      
      function getWordSprite() : Sprite;
      
      function moveSpWordToCenter() : void;
      
      function getOffsetPt() : Point;
      
      function setSpriteSize(param1:Sprite, param2:Number, param3:Number = 0, param4:Boolean = true) : void;
      
      function getDefaultMaxWidth() : Number;
      
      function get prettyImpressInfo() : PrettyImpressInfo;
      
      function resetWordStyle(param1:ImpressWordStyleInfo) : Sprite;
      
      function registerSpriteObserver(param1:IPrettyImpressObserver) : void;
      
      function removeSpriteObserver(param1:String) : void;
      
      function nextDisplayPerFrame() : void;
      
      function getValidSize() : Point;
   }
}

