// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changepetskin
{
   import com.fairygui.GComponent;
   import flash.display.Sprite;
   import flash.events.IEventDispatcher;
   
   public interface IInteractiveHDPosterUnit
   {
      
      function load() : void;
      
      function getDisplayObj() : Sprite;
      
      function getGObj() : GComponent;
      
      function getEventDispatcher() : IEventDispatcher;
   }
}

