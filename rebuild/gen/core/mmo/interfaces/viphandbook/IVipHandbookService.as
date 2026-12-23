// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.viphandbook
{
   import mmo.interfaces.IService;
   
   public interface IVipHandbookService extends IService
   {
      
      function show(param1:int = 3, param2:int = 0) : void;
      
      function dismiss() : void;
      
      function getVipPrivilegeConfigIds() : Array;
   }
}

