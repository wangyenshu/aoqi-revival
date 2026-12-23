// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changeable
{
   import flash.events.IEventDispatcher;
   
   public interface IChangeableCollection extends IEventDispatcher
   {
      
      function getObjects() : Array;
      
      function addObject(param1:IChangeableObject) : void;
      
      function removeObject(param1:IChangeableObject) : void;
   }
}

