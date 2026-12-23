// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.newactivity
{
   import flash.events.IEventDispatcher;
   import mmo.loader.CompactDomain;
   
   public interface INewActivity extends IEventDispatcher
   {
      
      function getActivityName() : String;
      
      function initActivity(param1:Object = null) : void;
      
      function disposeActivity(param1:Object = null) : void;
      
      function addActivityToContainer(param1:*, param2:Object = null, param3:CompactDomain = null) : void;
   }
}

