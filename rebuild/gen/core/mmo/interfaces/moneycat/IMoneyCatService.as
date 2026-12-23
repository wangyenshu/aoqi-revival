// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.moneycat
{
   import mmo.interfaces.IInitService;
   
   public interface IMoneyCatService extends IInitService
   {
      
      function show() : void;
      
      function close() : void;
      
      function showEntrance() : void;
      
      function getRemainCount() : int;
   }
}

