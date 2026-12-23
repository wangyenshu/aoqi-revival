// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.changeable
{
   import flash.events.IEventDispatcher;
   
   public interface IChangeableObject extends IEventDispatcher
   {
      
      function setValue(param1:String, param2:Object) : void;
      
      function getValue(param1:String) : Object;
   }
}

