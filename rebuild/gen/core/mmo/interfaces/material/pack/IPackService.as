// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.pack
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IPackService extends IMaterialService
   {
      
      function getPackById(param1:int) : Pack;
      
      function getMyPackById(param1:int) : UserPack;
   }
}

