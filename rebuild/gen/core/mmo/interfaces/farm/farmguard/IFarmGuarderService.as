// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.farm.farmguard
{
   import mmo.interfaces.IDispose;
   import mmo.interfaces.IService;
   
   public interface IFarmGuarderService extends IService, IDispose
   {
      
      function showGuarder(param1:FarmGuarderInfo, param2:Function, param3:*) : void;
   }
}

