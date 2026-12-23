// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.prettyimpress
{
   import flash.events.Event;
   import mmo.interfaces.IDispose;
   
   public interface IPrettyImpressObserver extends IDispose
   {
      
      function getObserverName() : String;
      
      function getEventList() : Array;
      
      function onEventCallback(param1:Event) : void;
      
      function getPriority() : int;
   }
}

