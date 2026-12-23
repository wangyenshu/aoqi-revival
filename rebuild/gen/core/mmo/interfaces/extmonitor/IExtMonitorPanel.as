// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.extmonitor
{
   import mmo.interfaces.IInitService;
   
   public interface IExtMonitorPanel extends IInitService
   {
      
      function show() : void;
      
      function close() : void;
      
      function printRecord() : void;
      
      function callSpec(param1:Object) : *;
   }
}

