// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.scrollstrategy
{
   import flash.display.DisplayObject;
   import mmo.interfaces.IDispose;
   import mmo.play.scene.AbstractScene;
   
   public interface IScrollStrategy extends IDispose
   {
      
      function register(param1:AbstractScene, param2:DisplayObject) : void;
      
      function activeStrategy() : void;
      
      function setFocusedObject(param1:DisplayObject) : void;
   }
}

