// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.messagebox
{
   import mmo.interfaces.IInitService;
   
   public interface IMessageBox extends IInitService
   {
      
      function insert(param1:int, param2:Array) : void;
      
      function remove(param1:int, param2:Number = 0) : void;
      
      function show(param1:int = 0) : void;
      
      function updateSwimmingAssistTimes(param1:int) : void;
      
      function updateAssistTimes(param1:int, param2:Boolean = false) : void;
      
      function startHandle() : void;
   }
}

