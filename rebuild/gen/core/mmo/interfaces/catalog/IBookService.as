// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.catalog
{
   import mmo.interfaces.IService;
   
   public interface IBookService extends IService
   {
      
      function showCatalog(param1:String, param2:int = 0) : void;
      
      function showCatalogAt(param1:String, param2:int, param3:int) : void;
   }
}

