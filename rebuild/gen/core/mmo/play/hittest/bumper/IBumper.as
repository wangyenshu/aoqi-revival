// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.hittest.bumper
{
   import flash.display.DisplayObject;
   import mmo.interfaces.IDispose;
   import mmo.play.hittest.checker.IBumpChecker;
   
   public interface IBumper extends IDispose
   {
      
      function getName() : String;
      
      function checkCollision() : void;
      
      function setChecker(param1:IBumpChecker) : void;
      
      function setHandleMode(param1:int) : void;
      
      function getFirstContent() : DisplayObject;
      
      function getSecondContent() : DisplayObject;
   }
}

