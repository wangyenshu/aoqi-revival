// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.secondpassword
{
   import mmo.interfaces.IInitService;
   
   public interface ISecondPasswordService extends IInitService
   {
      
      function showMainPanel() : void;
      
      function isNeedValidate(param1:int = -1) : Boolean;
   }
}

