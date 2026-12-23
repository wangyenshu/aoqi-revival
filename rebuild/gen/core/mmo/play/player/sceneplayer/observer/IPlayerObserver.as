// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer.observer
{
   import flash.events.Event;
   import mmo.interfaces.IDispose;
   
   public interface IPlayerObserver extends IDispose
   {
      
      function onPlayerEvent(param1:Event) : void;
      
      function getName() : String;
      
      function getEventList() : Array;
      
      function getPriority() : int;
   }
}

