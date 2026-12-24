// REVIVAL: see SignalBase (a stand-in for the Ash framework's signals).
package ash.signals
{
   public class Signal2 extends SignalBase
   {
      public function Signal2(type1:Class = null, type2:Class = null)
      {
         super();
      }

      public function dispatch(object1:*, object2:*) : void
      {
         this.call([object1,object2]);
      }
   }
}
