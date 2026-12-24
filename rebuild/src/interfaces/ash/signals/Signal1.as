// REVIVAL: see SignalBase (a stand-in for the Ash framework's signals).
package ash.signals
{
   public class Signal1 extends SignalBase
   {
      public function Signal1(type:Class = null)
      {
         super();
      }

      public function dispatch(object:*) : void
      {
         this.call([object]);
      }
   }
}
