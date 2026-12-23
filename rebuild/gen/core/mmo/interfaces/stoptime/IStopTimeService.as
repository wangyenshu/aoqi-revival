// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.stoptime
{
   import mmo.interfaces.IInitService;
   
   public interface IStopTimeService extends IInitService
   {
      
      function setCountTimeFuncReverse(param1:Function) : void;
      
      function setCountTimeClose() : void;
      
      function setCountTimeOpen() : void;
      
      function getFuncState() : Boolean;
      
      function isPanelOpen() : Boolean;
      
      function setIsPause(param1:Boolean) : void;
   }
}

