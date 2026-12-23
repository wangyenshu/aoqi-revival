// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ridecardhandbook
{
   import mmo.interfaces.IService;
   
   public interface IRidecardHandbookService extends IService
   {
      
      function hasDone(param1:Array) : void;
      
      function handle(param1:int, param2:int) : void;
      
      function show() : void;
      
      function showWithPet(param1:int) : void;
   }
}

