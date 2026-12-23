// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.energy
{
   import mmo.interfaces.IInitService;
   
   public interface IEnergyService extends IInitService
   {
      
      function getCurrentEnergy() : int;
      
      function getMaxEnergy() : int;
      
      function showEnergyPanel() : void;
   }
}

