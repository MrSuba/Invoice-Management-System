function saveInvoice() {
    var xhr = new XMLHttpRequest();
    xhr.open("POST", "invoice", true);
    xhr.setRequestHeader("Content-type", "application/x-www-form-urlencoded");

    var data = "customerName=" + document.getElementById("customerName").value +
        "&invoiceDate=" + document.getElementById("invoiceDate").value +
        "&amount=" + document.getElementById("amount").value;

    xhr.onreadystatechange = function () {
        if (xhr.readyState === 4 && xhr.status === 200) {
            document.getElementById("msg").innerHTML = xhr.responseText;
        }
    };
    xhr.send(data);
}