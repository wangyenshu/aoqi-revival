// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.powertower
{
   import mmo.interfaces.IDownloadInitService;
   
   public interface IPowerTowerService extends IDownloadInitService
   {
      
      function showMainPanel() : void;
      
      function get successLayer() : int;
      
      function get historyTopLayer() : int;
   }
}

