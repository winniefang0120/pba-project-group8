# Run through ../run_report_checks.R. All test forecasts use earlier data only.
growth_data <- d
growth_data$growth <- c(NA, diff(log(d$taiwan_export_musd)))
growth_data$prior_growth <- c(NA, head(growth_data$growth, -1))
growth_data$wsts_growth <- c(NA, diff(log(d$wsts_apac_lag2_musd)))
initial <- growth_data$date >= min(train$date) & growth_data$date <= max(train$date)

level_forms <- list(taiwan_export_musd ~ lag1 + month,
                    taiwan_export_musd ~ lag1 + month + wsts_apac_lag2_musd)
growth_forms <- list(growth ~ prior_growth + month,
                     growth ~ prior_growth + month + wsts_growth)
extra_labels <- c("Expanding regression", "Expanding regression + WSTS",
                  "Fixed log growth", "Fixed log growth + WSTS",
                  "Expanding log growth", "Expanding log growth + WSTS")
extra <- matrix(NA_real_, nrow(test), length(extra_labels), dimnames = list(NULL, extra_labels))
for (i in seq_len(nrow(test))) {
  target <- test$date[i]
  available <- growth_data$date >= min(train$date) & growth_data$date < target
  row <- growth_data[growth_data$date == target, ]
  for (j in 1:2) {
    extra[i,j] <- predict(lm(level_forms[[j]], growth_data[available, ]), row)
    extra[i,j+2] <- row$lag1 * exp(predict(lm(growth_forms[[j]], growth_data[initial, ]), row))
    extra[i,j+4] <- row$lag1 * exp(predict(lm(growth_forms[[j]], growth_data[available, ]), row))
  }
}

# Bartlett Newey–West standard errors for a sample mean, without prewhitening.
# Prespecify a six-month maximum lag for comparability across forecasts.
hac <- function(x, max_lag = 6L) {
  z <- x - mean(x)
  n <- length(x)
  gamma <- vapply(seq_len(max_lag), function(k) sum(z[(k+1):n]*z[1:(n-k)])/n, numeric(1))
  se <- sqrt((sum(z^2)/n + 2*sum((1-seq_len(max_lag)/(max_lag+1))*gamma))/n)
  c(lower=mean(x)-qnorm(.975)*se, upper=mean(x)+qnorm(.975)*se,
    p_value=2*pnorm(-abs(mean(x)/se)))
}
core <- c("naive","seasonal_naive","regression","regression_wsts","sarima","sarima_wsts","ets","ets_constant","ets_wsts")
core_labels <- c("Naive","Seasonal naive","Regression","Regression + WSTS","SARIMA","SARIMA + WSTS","ETS","ETS + constant","ETS + WSTS")
predictions <- cbind(as.matrix(pred[core]), extra)
colnames(predictions) <- c(core_labels, extra_labels)
stopifnot(nrow(predictions)==92, all(is.finite(predictions)))
signed <- -sweep(predictions, 1, pred$actual)
loss <- abs(signed)
all_accuracy <- data.frame(model=colnames(loss), MAE=colMeans(loss),
                           RMSE=sqrt(colMeans(signed^2)),
                           MAPE=100*colMeans(loss/pred$actual),
                           t(vapply(seq_len(ncol(loss)), function(j) hac(loss[,j]), numeric(3))),
                           row.names=NULL)
write.csv(all_accuracy, "submission_model_accuracy.csv", row.names=FALSE)
pair_indexes <- rbind(c(4,3),c(6,5),c(9,7),c(11,10),c(13,12),c(15,14),
                      c(5,3),c(5,1),c(7,1),c(14,3),c(6,7),c(5,7))
paired <- function(keep, indexes) {
  do.call(rbind, lapply(seq_len(nrow(indexes)), function(i) {
    a <- indexes[i,1]; b <- indexes[i,2]
    delta <- loss[keep,a]-loss[keep,b]
    h <- hac(delta)
    data.frame(model=colnames(loss)[a], baseline=colnames(loss)[b],
               difference=mean(delta), lower=h[1], upper=h[2], hac_p=h[3],
               dm_mae_p=forecast::dm.test(signed[keep,a],signed[keep,b],h=1,power=1)$p.value,
               dm_mse_p=forecast::dm.test(signed[keep,a],signed[keep,b],h=1,power=2)$p.value,
               row.names=NULL)
  }))
}
write.csv(paired(rep(TRUE,nrow(pred)),pair_indexes), "submission_paired_accuracy.csv", row.names=FALSE)
write.csv(paired(test$date<as.Date("2026-01-01"),pair_indexes[1:3,]), "submission_excluding_2026.csv", row.names=FALSE)

# Prediction intervals for individual future observations, rather than MAE.
lower <- upper <- matrix(NA_real_,nrow(test),5)
lower[,1:2] <- cbind(predict(lm1,test,interval="prediction")[,"lwr"],predict(lm2,test,interval="prediction")[,"lwr"])
upper[,1:2] <- cbind(predict(lm1,test,interval="prediction")[,"upr"],predict(lm2,test,interval="prediction")[,"upr"])
for (i in seq_len(nrow(test))) {
  before <- rbind(train,test[seq_len(i-1),])
  yy <- ts(before$taiwan_export_musd,start=c(1989,2),frequency=12)
  zz <- matrix(before$wsts_apac_lag2_musd,ncol=1,dimnames=list(NULL,"wsts_lag2"))
  next_z <- matrix(test$wsts_apac_lag2_musd[i],ncol=1,dimnames=list(NULL,"wsts_lag2"))
  f <- list(forecast::forecast(forecast::Arima(yy,model=fit_a),h=1,level=95),
            forecast::forecast(forecast::Arima(yy,model=fit_b,xreg=zz),xreg=next_z,h=1,level=95),
            forecast::forecast(forecast::ets(yy,model=ets_fit,use.initial.values=TRUE),h=1,level=95))
  lower[i,3:5] <- vapply(f,function(x) as.numeric(x$lower),numeric(1))
  upper[i,3:5] <- vapply(f,function(x) as.numeric(x$upper),numeric(1))
}
coverage <- function(j) {
  n <- nrow(test)
  covered <- sum(lower[,j]<=pred$actual & pred$actual<=upper[,j])
  phat <- covered/n
  z <- qnorm(.975)
  center <- (phat+z^2/(2*n))/(1+z^2/n)
  radius <- z*sqrt(phat*(1-phat)/n+z^2/(4*n^2))/(1+z^2/n)
  width <- upper[,j]-lower[,j]
  score <- width + 40*pmax(lower[,j]-pred$actual,0) + 40*pmax(pred$actual-upper[,j],0)
  c(covered=covered, coverage=phat, lower=center-radius, upper=center+radius,
    mean_width=mean(width), winkler=mean(score))
}
interval_results <- data.frame(model=core_labels[c(3:7)], t(vapply(1:5,coverage,numeric(6))))
write.csv(interval_results, "submission_prediction_intervals.csv", row.names=FALSE)

png("submission_paired_mae.png",width=1700,height=710,res=180)
par(mar=c(4.3,15,1.3,1),las=1,bty="l")
results <- paired(rep(TRUE,nrow(pred)),pair_indexes[1:6,])
positions <- rev(seq_len(nrow(results)))
plot(results$difference,positions,xlim=range(c(0,results$lower,results$upper)),
     yaxt="n",ylab="",xlab="Change in MAE after adding WSTS (US$ million)",pch=16,col="#126873")
abline(v=0,col="#555555",lty=2)
segments(results$lower,positions,results$upper,positions,col="#126873",lwd=2)
axis(2,at=positions,labels=results$baseline,tick=FALSE,cex.axis=.9)
dev.off()

correlation_data <- data.frame(
  sample = c("Full sample, levels", "Full sample, monthly log growth"),
  months = c(nrow(d), sum(complete.cases(growth_data[c("growth", "wsts_growth")]))),
  pearson_r = c(cor(d$taiwan_export_musd, d$wsts_apac_lag2_musd),
                cor(growth_data$growth, growth_data$wsts_growth, use="complete.obs"))
)
write.csv(correlation_data,"submission_correlations.csv",row.names=FALSE)

png("submission_full_mae.png",width=1400,height=800,res=150)
par(mar=c(4,11,3,2))
barplot(rev(all_accuracy$MAE[1:9]),names.arg=rev(core_labels),horiz=TRUE,las=1,
        col=rev(ifelse(core_labels=="SARIMA + WSTS","#177a8a","#adb9c2")),
        border=NA,xlab="MAE (US$ million)",main="Test-period forecast error by method")
dev.off()
