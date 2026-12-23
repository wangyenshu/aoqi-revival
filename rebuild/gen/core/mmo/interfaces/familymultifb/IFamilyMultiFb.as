// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.familymultifb
{
   import mmo.interfaces.IInitService;
   
   public interface IFamilyMultiFb extends IInitService
   {
      
      function showGroupPanel() : void;
      
      function getMyPassInfo() : FamilyMultiFbMyPassInfo;
      
      function get isOpen() : Boolean;
      
      function showExchangePanel() : void;
   }
}

