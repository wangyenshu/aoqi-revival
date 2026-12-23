// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house
{
   import mmo.interfaces.IService;
   
   public interface IHouseDecorator extends IService
   {
      
      function preDecorate() : void;
      
      function decorate() : void;
      
      function close() : void;
   }
}

