// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.exchange
{
   public interface IExchangePacker
   {
      
      function getExchangeInfo(param1:Function) : void;
      
      function getExchangeNumArray() : Array;
      
      function addUpdateCallback(param1:int, param2:Function, param3:Boolean = true) : void;
      
      function addExComfirmCallback(param1:int, param2:Function) : void;
      
      function get curSelecetIndex() : int;
   }
}

