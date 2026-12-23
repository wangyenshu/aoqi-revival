// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import mmo.interfaces.IService;
   
   public interface IMaterialFactory extends IService
   {
      
      function getService(param1:int) : IMaterialService;
   }
}

