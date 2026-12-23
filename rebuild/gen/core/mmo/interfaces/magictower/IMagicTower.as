// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.magictower
{
   import mmo.interfaces.IDispose;
   import mmo.interfaces.IService;
   
   public interface IMagicTower extends IService, IDispose
   {
      
      function enterTower() : void;
      
      function showEnterPanel() : void;
   }
}

