// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.warriortower
{
   import mmo.interfaces.IInitService;
   
   public interface IWarriorTowerService extends IInitService
   {
      
      function showSelectPanel() : void;
      
      function get enterTowerLayer() : int;
      
      function showAnnouncement() : void;
   }
}

